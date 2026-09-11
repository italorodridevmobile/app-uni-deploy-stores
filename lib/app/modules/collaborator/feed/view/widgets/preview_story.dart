import 'package:flutter/material.dart';
import 'package:flutter_stories_editor/flutter_stories_view.dart';
import 'package:flutter_stories_editor/models/story_model.dart';

class PreviewStory extends StatefulWidget {
  const PreviewStory({super.key});

  @override
  State<PreviewStory> createState() => _PreviewStoryState();
}

class _PreviewStoryState extends State<PreviewStory> {
  @override
  Widget build(BuildContext context) {
    return FlutterStoriesViewer(storyModel: StoryModel());
  }
}