import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

class FileUploader extends StatefulWidget {
  final Function(String?) onFileSelected;
  final String? initialImageUrl;
  final String buttonText;
  final bool allowMultiple;
  final List<String> allowedExtensions;

  const FileUploader({
    Key? key,
    required this.onFileSelected,
    this.initialImageUrl,
    this.buttonText = 'Upload Image',
    this.allowMultiple = false,
    this.allowedExtensions = const ['jpg', 'jpeg', 'png', 'gif'],
  }) : super(key: key);

  @override
  State<FileUploader> createState() => _FileUploaderState();
}

class _FileUploaderState extends State<FileUploader> {
  String? _selectedFileName;
  Uint8List? _selectedFileBytes;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialImageUrl != null) {
      _selectedFileName = widget.initialImageUrl!.split('/').last;
    }
  }

  Future<void> _pickFile() async {
    try {
      setState(() {
        _isUploading = true;
      });

      if (kIsWeb) {
        // For web, use file_picker
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: widget.allowedExtensions,
          allowMultiple: widget.allowMultiple,
          withData: true,
        );

        if (result != null && result.files.isNotEmpty) {
          final file = result.files.first;
          setState(() {
            _selectedFileName = file.name;
            _selectedFileBytes = file.bytes;
          });
          
          // For now, we'll just return the file name
          // In a real implementation, you'd upload to your backend
          widget.onFileSelected(_selectedFileName);
        }
      } else {
        // For mobile/desktop, use image_picker
        final ImagePicker picker = ImagePicker();
        final XFile? image = await picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1920,
          maxHeight: 1080,
          imageQuality: 85,
        );

        if (image != null) {
          final bytes = await image.readAsBytes();
          setState(() {
            _selectedFileName = image.name;
            _selectedFileBytes = bytes;
          });
          
          widget.onFileSelected(image.path);
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking file: $e')),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  void _removeFile() {
    setState(() {
      _selectedFileName = null;
      _selectedFileBytes = null;
    });
    widget.onFileSelected(null);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Upload button
        ElevatedButton.icon(
          onPressed: _isUploading ? null : _pickFile,
          icon: _isUploading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.upload_file),
          label: Text(_isUploading ? 'Uploading...' : widget.buttonText),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Selected file display
        if (_selectedFileName != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey.shade50,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.image,
                  color: Colors.indigo,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _selectedFileName!,
                    style: const TextStyle(fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  onPressed: _removeFile,
                  icon: const Icon(Icons.close, size: 18),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Image preview (web only for now)
          if (kIsWeb && _selectedFileBytes != null) ...[
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(
                  _selectedFileBytes!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: Icon(
                          Icons.broken_image,
                          color: Colors.grey,
                          size: 48,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ],
        
        // Help text
        if (_selectedFileName == null) ...[
          Text(
            'Supported formats: ${widget.allowedExtensions.join(', ').toUpperCase()}',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ],
    );
  }
}
