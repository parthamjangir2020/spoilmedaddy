import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:spoilmedaddy/app_config.dart';
import 'package:spoilmedaddy/custom/toast_component.dart';
import 'package:spoilmedaddy/helpers/shared_value_helper.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class PurchasedDigitalProductCard extends StatefulWidget
    with WidgetsBindingObserver {
  final int? id;
  final String? image;
  final String? name;

  PurchasedDigitalProductCard({super.key, this.id, this.image, this.name});

  @override
  _PurchasedDigitalProductCardState createState() =>
      _PurchasedDigitalProductCardState();
}

class _PurchasedDigitalProductCardState
    extends State<PurchasedDigitalProductCard> {
  final ReceivePort _port = ReceivePort();

  @pragma('vm:entry-point')
  static void downloadCallback(String id, int status, int progress) {
    final SendPort? send =
        IsolateNameServer.lookupPortByName('downloader_send_port');
    send?.send([id, status, progress]);
  }

  @override
  void initState() {
    super.initState();
    IsolateNameServer.registerPortWithName(
        _port.sendPort, 'downloader_send_port');
    _port.listen((dynamic data) {
      if (data[2] >= 100) {
        ToastComponent.showDialog(
          "File has downloaded successfully.",
        );
      }
      setState(() {});
    });
    FlutterDownloader.registerCallback(downloadCallback);
  }

  @override
  void dispose() {
    IsolateNameServer.removePortNameMapping('downloader_send_port');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // decoration: BoxDecoration(color: Colors.white),
      child: Column(
        children: <Widget>[
          AspectRatio(
            aspectRatio: 1,
            child: SizedBox(
              width: double.infinity,
              child: ClipRRect(
                clipBehavior: Clip.hardEdge,
                borderRadius: BorderRadius.circular(10),
                child: FadeInImage.assetNetwork(
                  placeholder: 'assets/placeholder.png',
                  image: widget.image ?? 'assets/placeholder.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(0, 12, 0, 0),
            child: Text(
              widget.name ?? 'No name',
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              style: TextStyle(
                color: Color(0xff6B7377),
                fontSize: 12,
                height: 1.2,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          InkWell(
            onTap: requestDownload,
            child: Container(
              height: 24,
              width: 170,
              margin: EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: Color(0xffE5411C),
                borderRadius: BorderRadius.circular(3.0),
              ),
              child: Center(
                child: Text(
                  'Download',
                  style: TextStyle(
                    fontFamily: 'Public Sans',
                    fontSize: 10,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    height: 1.8,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> requestDownload() async {
    try {
      final folder = await createFolder();
      String? taskid = await FlutterDownloader.enqueue(
        url: '${AppConfig.BASE_URL}/purchased-products/download/${widget.id}',
        saveInPublicStorage: false,
        savedDir: folder,
        showNotification: true,
        headers: {
          "Authorization": "Bearer ${access_token.$}",
          "System-Key": AppConfig.system_key,
        },
      );
      
      if (taskid == null) {
        throw Exception('Failed to start download task');
      }
      
      // Log successful download initiation
      await FirebaseCrashlytics.instance.log('Digital product download started: ${widget.id}');
      
    } catch (e, stackTrace) {
      // Log error to Crashlytics for investigation
      await FirebaseCrashlytics.instance.recordError(
        e,
        stackTrace,
        reason: 'Digital product download failed for ID: ${widget.id}',
      );
      
      debugPrint('Digital product download error: $e');
      
      // Show user-friendly error message if context is available
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<String> createFolder() async {
    final dirPath = Platform.isIOS
        ? (await getApplicationDocumentsDirectory()).path
        : "storage/emulated/0/Download/";

    final dir = Directory(dirPath);

    final status = await Permission.storage.status;
    if (!status.isGranted) {
      await Permission.storage.request();
    }
    if (await dir.exists()) {
      return dir.path;
    } else {
      await dir.create(recursive: true);
      return dir.path;
    }
  }
}
