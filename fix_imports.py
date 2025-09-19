import os
import re

def fix_imports_in_file(file_path):
    """Fix import statements in a single Dart file"""
    try:
        with open(file_path, 'r', encoding='utf-8') as file:
            content = file.read()
        
        # Replace the old package name with the new one
        updated_content = content.replace(
            'package:spoilmedaddy/',
            'package:spoilmedaddy/'
        )
        
        # Only write if there were changes
        if updated_content != content:
            with open(file_path, 'w', encoding='utf-8') as file:
                file.write(updated_content)
            print(f"Updated: {file_path}")
            return True
        return False
    except Exception as e:
        print(f"Error processing {file_path}: {e}")
        return False

def fix_all_imports(root_dir):
    """Fix imports in all Dart files in the project"""
    updated_files = 0
    
    for root, dirs, files in os.walk(root_dir):
        for file in files:
            if file.endswith('.dart'):
                file_path = os.path.join(root, file)
                if fix_imports_in_file(file_path):
                    updated_files += 1
    
    print(f"\nTotal files updated: {updated_files}")

if __name__ == "__main__":
    # Set the root directory to the lib folder
    lib_dir = r"c:\Users\erson\Downloads\tt\spoilmedaddy-android-app\lib"
    
    print("Starting import fix process...")
    fix_all_imports(lib_dir)
    print("Import fix process completed!")