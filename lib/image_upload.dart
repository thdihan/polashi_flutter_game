import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:polashi_flutter_game/widgets/button.dart';

class ImageUpload extends StatefulWidget {
  const ImageUpload({super.key});

  @override
  State<ImageUpload> createState() => _ImageUploadState();
}

class _ImageUploadState extends State<ImageUpload> {
  XFile? _image;
  UploadTask? _uploadTask;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text("My App"),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Column(
            children: [
              const SizedBox(height: 50),
              Align(
                alignment: Alignment.center,
                child: _image == null
                    ? InkWell(
                        onTap: () async {
                          // TODO: Implement image upload
                          final picture = await ImagePicker()
                              .pickImage(source: ImageSource.gallery);
                          if (picture != null) {
                            setState(() {
                              _image = picture;
                            });
                          }
                        },
                        child: const CircleAvatar(
                          radius: 150,
                          child: Icon(Icons.camera_alt, size: 50),
                        ),
                      )
                    : Image.file(File(_image!.path)),
              ),
              const SizedBox(height: 30),
              CustomButton(
                label: "Upload",
                onPressed: () async {
                  // TODO: Implement image upload
                  final ref = FirebaseStorage.instance
                      .ref()
                      .child("images/${_image?.name}");
                  _uploadTask = ref.putFile(File(_image!.path));
                  final snapshot = await _uploadTask!.whenComplete(() => null);
                  final url = await snapshot.ref.getDownloadURL();
                  print("DOWNBLOAD URL: $url");
                },
              ),
              buildProress(),
            ],
          ),
        ));
  }

  buildProress() {
    return StreamBuilder(
        stream: _uploadTask?.snapshotEvents,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final data = snapshot.data!;
            double progress = data.bytesTransferred / data.totalBytes;
            return CircularProgressIndicator(
              value: progress,
              color: Colors.green,
              backgroundColor: Colors.grey,
            );
          } else {
            return const SizedBox.shrink();
          }
        });
  }
}
