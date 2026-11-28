import 'package:material_ui/material_ui.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart' as dom;

class HtmlRenderer extends StatelessWidget {
  final String html;

  const HtmlRenderer({super.key, required this.html});

  @override
  Widget build(BuildContext context) {
    final document = html_parser.parse(html);
    final body = document.body;

    if (body == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: body.children.map(_buildBlock).toList(),
    );
  }

  Widget _buildBlock(dom.Element element) {
    switch (element.localName) {

      case 'p':
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 16, color: Colors.black),
              children: _parseInline(element.nodes),
            ),
          ),
        );

      case 'h1':
      case 'h2':
      case 'h3':
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            element.text,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        );

      case 'ul':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: element.children.map((li) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("• "),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(color: Colors.black),
                      children: _parseInline(li.nodes),
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        );

      default:
        return const SizedBox();
    }
  }

  List<TextSpan> _parseInline(List<dom.Node> nodes) {
    List<TextSpan> spans = [];

    for (var node in nodes) {
      if (node is dom.Text) {
        spans.add(TextSpan(text: node.text));
      }

      if (node is dom.Element) {

        if (node.localName == 'strong') {
          spans.add(TextSpan(
            text: node.text,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ));
        }

        if (node.localName == 'a') {
          spans.add(TextSpan(
            text: node.text,
            style: const TextStyle(
              color: Colors.blue,
              decoration: TextDecoration.underline,
            ),
          ));
        }
      }
    }

    return spans;
  }
}
