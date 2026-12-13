import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:re_highlight/languages/all.dart';
import 'package:re_highlight/re_highlight.dart';
import 'package:re_highlight/styles/atom-one-dark.dart';

import 'app_dimens.dart';
import 'app_palette.dart';
import 'app_type.dart';

abstract final class MarkdownTheme {
  static final Highlight _highlight = Highlight()
    ..registerLanguages(builtinAllLanguages);

  static const _codeBackground = Color(0xFF15141F);

  static MarkdownStyleSheet styleSheet(BuildContext context) {
    final palette = AppPalette.of(context);
    final body = AppType.body(palette.ink);
    final quoteRadius = BorderRadius.circular(AppDimens.rLg);

    return MarkdownStyleSheet(
      p: body,
      pPadding: const EdgeInsets.only(top: AppDimens.xs),
      h1: AppType.display(
        size: 24,
        weight: 500,
        height: 1.25,
        color: palette.inkDeep,
      ),
      h1Padding: const EdgeInsets.only(top: AppDimens.md),
      h2: AppType.display(
        size: 20,
        weight: 500,
        height: 1.28,
        color: palette.inkDeep,
      ),
      h2Padding: const EdgeInsets.only(top: AppDimens.lg),
      h3: AppType.display(
        size: 18,
        weight: 500,
        height: 1.25,
        color: palette.inkDeep,
      ),
      h3Padding: const EdgeInsets.only(top: AppDimens.base),
      em: body.copyWith(fontStyle: FontStyle.italic),
      strong: AppType.taskTitle(palette.inkDeep),
      del: body.copyWith(
        color: palette.steel,
        decoration: TextDecoration.lineThrough,
      ),
      a: AppType.body(palette.primary).copyWith(
        fontWeight: FontWeight.w600,
        decoration: TextDecoration.underline,
        decorationColor: palette.primary.withValues(alpha: 0.4),
      ),
      blockquote: body.copyWith(color: palette.slate),
      blockquotePadding: const EdgeInsets.fromLTRB(
        AppDimens.md,
        AppDimens.sm,
        AppDimens.md,
        AppDimens.sm,
      ),
      blockquoteDecoration: BoxDecoration(
        color: palette.primarySoft,
        borderRadius: BorderRadius.horizontal(
          left: Radius.zero,
          right: quoteRadius.topRight,
        ),
        border: Border(left: BorderSide(color: palette.primary, width: 3)),
      ),
      code: TextStyle(
        fontFamily: 'monospace',
        fontSize: 13.5,
        color: palette.primaryDeep,
      ),
      codeblockPadding: const EdgeInsets.all(AppDimens.base),
      codeblockDecoration: BoxDecoration(
        color: _codeBackground,
        borderRadius: BorderRadius.circular(AppDimens.rXl),
      ),
      listBullet: body.copyWith(color: palette.primary),
      listIndent: 22,
      listBulletPadding: const EdgeInsets.only(right: AppDimens.xs),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: palette.hairlineSoft)),
      ),
      tableHead: AppType.taskTitle(palette.inkDeep),
      tableBody: AppType.bodySmall(palette.ink),
      tableBorder: TableBorder.all(color: palette.hairlineSoft),
      tableCellsPadding: const EdgeInsets.symmetric(
        horizontal: AppDimens.sm,
        vertical: AppDimens.xs,
      ),
      tableHeadAlign: TextAlign.left,
      blockSpacing: AppDimens.xs,
      checkbox: body.copyWith(color: palette.primary),
    );
  }

  static Map<String, MarkdownElementBuilder> builders(BuildContext context) {
    final palette = AppPalette.of(context);
    return {
      'pre': _CodeBlockBuilder(palette),
      'code': _InlineCodeBuilder(palette),
    };
  }

  static TextSpan highlightCode(String code, String? language, TextStyle base) {
    final theme = <String, TextStyle>{
      ...atomOneDarkTheme,
      'root': base,
    };
    final renderer = TextSpanRenderer(base, theme);
    if (_highlight.getLanguage(language ?? '') != null) {
      _highlight
          .highlight(code: code, language: language!)
          .render(renderer);
    } else {
      _highlight.justTextHighlightResult(code).render(renderer);
    }
    return renderer.span ?? TextSpan(text: code, style: base);
  }
}

class _CodeBlockBuilder extends MarkdownElementBuilder {
  _CodeBlockBuilder(this.palette);

  final AppPalette palette;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final codeElement = element.children
        ?.whereType<md.Element>()
        .cast<md.Element?>()
        .firstWhere((child) => child?.tag == 'code', orElse: () => null);
    final source = (codeElement?.textContent ?? element.textContent).trimRight();
    final languageClass =
        codeElement?.attributes['class'] ?? element.attributes['class'];
    final language = languageClass?.replaceFirst('language-', '').trim();

    final base = TextStyle(
      fontFamily: 'monospace',
      fontSize: 13.5,
      height: 1.5,
      color: const Color(0xFFE6E6F0),
    );

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: AppDimens.xs),
      padding: const EdgeInsets.all(AppDimens.base),
      decoration: BoxDecoration(
        color: MarkdownTheme._codeBackground,
        borderRadius: BorderRadius.circular(AppDimens.rXl),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: RichText(
          text: MarkdownTheme.highlightCode(source, language, base),
        ),
      ),
    );
  }
}

class _InlineCodeBuilder extends MarkdownElementBuilder {
  _InlineCodeBuilder(this.palette);

  final AppPalette palette;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: palette.primarySoft,
        borderRadius: BorderRadius.circular(AppDimens.rMd),
      ),
      child: Text(
        element.textContent,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 13.5,
          color: palette.primaryDeep,
        ),
      ),
    );
  }
}
