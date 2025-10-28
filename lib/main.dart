import 'package:flutter/material.dart';
import 'package:custom_scaffold/custom_scaffold.dart';
import 'package:custom_scaffold/video_playerbox.dart';

void main() {
  runApp(const MaterialApp(home: HomePage()));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool fullscreen = false;

  @override
  Widget build(context) {
    final appBarWidget = Container(
      color: Colors.blue,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          const Expanded(
            child: Center(
              child: Text(
                'Welcome to Hendshake App',
                style: TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
          Row(
            children: [
              const Text(
                'Fullscreen',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
              Switch(
                value: fullscreen,
                activeThumbColor: Colors.white,
                inactiveThumbColor: Colors.white70,
                onChanged: (v) => setState(() {
                  fullscreen = v;
                }),
              ),
            ],
          ),
        ],
      ),
    );

    // Build a sliver list where the first item is a video player box
    final bodySliver = SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index == 0) {
            // Video at top - uses VideoPlayerBox which preserves aspect ratio
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                height: 220,
                child: VideoPlayerBox(
                  url:
                      'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
                  width: double.infinity,
                  height: 220,
                  autoPlay: false,
                  looping: true,
                ),
              ),
            );
          }
          // Remaining items
          final itemIndex = index - 1;
          return ListTile(title: Text('Item #$itemIndex'));
        },
        childCount: 1 + 100, // 1 video + 100 list items
      ),
    );

    return CustomSliverScaffold(
      appBar: appBarWidget,
      appBarHeight: 30,
      bodySliver: bodySliver,
      fullscreen: fullscreen,
    );
  }
}