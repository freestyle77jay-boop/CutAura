import 'package:flutter/material.dart';
import 'package:pro_video_editor/pro_video_editor.dart';

void main() => runApp(const CutAuraApp());

class CutAuraApp extends StatelessWidget {
  const CutAuraApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const CutAuraEditor(),
    );
  }
}

class CutAuraEditor extends StatefulWidget {
  const CutAuraEditor({super.key});
  @override
  State<CutAuraEditor> createState() => _CutAuraEditorState();
}

class _CutAuraEditorState extends State<CutAuraEditor> {
  // Yahan hum CapCut jaisa pro layout bana rahe hain
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("CutAura Pro Editor")),
      body: Column(
        children: [
          Expanded(child: Container(color: Colors.black, child: const Center(child: Text("Preview Area")))),
          Container(
            height: 200,
            color: const Color(0xFF1A1A1A),
            child: Column(
              children: [
                const ListTile(title: Text("Timeline", style: TextStyle(fontSize: 12))),
                Expanded(child: Container(color: Colors.grey[900])),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    IconButton(icon: const Icon(Icons.content_cut), onPressed: () {}),
                    IconButton(icon: const Icon(Icons.text_fields), onPressed: () {}),
                    IconButton(icon: const Icon(Icons.music_note), onPressed: () {}),
                    IconButton(icon: const Icon(Icons.filter_list), onPressed: () {}),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
