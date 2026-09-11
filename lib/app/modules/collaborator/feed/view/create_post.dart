import 'package:app_colabora_unimedjp/app/modules/collaborator/feed/controller/create_post.controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stories_editor/flutter_stories_editor.dart';
import 'package:get/get.dart';

class CreatePostPage extends GetView<CreatePostController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FlutterStoriesEditor(
          backgroundColor: Colors.black,
          controller: controller.editorController,
          onClose: (StoryModel story) {},
          onDone: (StoryModel story) {},
          topBar: AppBar(
            actions: [
              IconButton(
                onPressed: () {
                  controller.getPhotoFromGallery();
                },
                icon: Icon(Icons.photo_library_outlined),
              ),
              SizedBox(width: 10),
              IconButton(
                onPressed: () {
                  controller.getPhotoFromCamera();
                },
                icon: Icon(Icons.camera),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
