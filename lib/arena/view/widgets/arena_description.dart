part of '../arena_screen.dart';

class _ArenaDescription extends StatelessWidget {
  const _ArenaDescription(this.source);

  final String source;

  static final _escapedMarkup = RegExp(
    r'&lt;/?(?:p|h[1-6]|li|ul|ol|strong|em|div|br|span)\b',
    caseSensitive: false,
  );
  static final _blockTags = {
    'article',
    'blockquote',
    'div',
    'h1',
    'h2',
    'h3',
    'h4',
    'h5',
    'h6',
    'ol',
    'p',
    'section',
    'ul',
  };
  static final _headingTags = {'h1', 'h2', 'h3', 'h4', 'h5', 'h6'};
  static final _ignoredTags = {
    'iframe',
    'script',
    'style',
    'template',
    'noscript',
  };

  @override
  Widget build(BuildContext context) {
    var fragment = html_parser.parseFragment(source);
    if (fragment.children.isEmpty && _escapedMarkup.hasMatch(source)) {
      fragment = html_parser.parseFragment(fragment.text ?? '');
    }
    final content = _spans(fragment.nodes);
    return Text.rich(
      TextSpan(children: content),
      style: _detailStyle.copyWith(height: 1.45),
    );
  }

  List<InlineSpan> _spans(List<html_dom.Node> nodes) {
    const lineBreak = TextSpan(text: '\n');
    final spans = <InlineSpan>[];
    for (final (index, node) in nodes.indexed) {
      if (node is html_dom.Text) {
        spans.add(TextSpan(text: node.data));
      } else if (node is html_dom.Element) {
        final tag = node.localName;
        if (_ignoredTags.contains(tag)) continue;
        if (tag == 'br') {
          spans.add(lineBreak);
          continue;
        }
        if (tag == 'ol' || tag == 'ul') {
          var index = 1;
          for (final item in node.children.where(
            (child) => child.localName == 'li',
          )) {
            if (spans.isNotEmpty) spans.add(lineBreak);
            spans.add(TextSpan(text: tag == 'ol' ? '${index++}. ' : '• '));
            spans.addAll(_spans(item.nodes));
          }
          continue;
        }
        if (_blockTags.contains(tag) && spans.isNotEmpty) {
          spans.addAll([lineBreak, lineBreak]);
        }
        final style = switch (tag) {
          'strong' || 'b' => const TextStyle(fontWeight: FontWeight.w700),
          'em' || 'i' => const TextStyle(fontStyle: FontStyle.italic),
          _ when _headingTags.contains(tag) => _headingStyle,
          _ => null,
        };
        spans.add(TextSpan(style: style, children: _spans(node.nodes)));
        final next = index + 1 < nodes.length ? nodes[index + 1] : null;
        if (_blockTags.contains(tag) &&
            next is html_dom.Text &&
            next.data.trim().isNotEmpty) {
          spans.addAll([lineBreak, lineBreak]);
        }
      }
    }
    return spans;
  }
}
