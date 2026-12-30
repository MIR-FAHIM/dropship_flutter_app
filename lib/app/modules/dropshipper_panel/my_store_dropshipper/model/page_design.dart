import 'dart:convert';

import '../../../../api_providers/json_api.dart';

/// Colours, texts and sections of a landing page, by the same rules as the
/// website: what is missing or wrong comes from the template.
class PageDesign {
  static const templates = {
    'default': 'Default',
    'modern': 'Modern',
    'classic': 'Classic',
    'minimal': 'Minimal',
    'bold': 'Bold',
  };
  static const fonts = {
    'clean': 'Clean',
    'system': 'System',
    'friendly': 'Friendly',
    'elegant': 'Elegant',
  };
  static const styles = {
    'classic': 'Classic',
    'modern': 'Modern',
    'minimal': 'Minimal',
    'bold': 'Bold',
  };
  static const alignments = {'left': 'Left', 'center': 'Center'};
  static const imagePositions = {
    'top': 'Top',
    'left': 'Left',
    'right': 'Right',
  };
  static const colors = {
    'primary_color': 'Primary Color',
    'secondary_color': 'Secondary Color',
    'background_color': 'Background Color',
    'text_color': 'Text Color',
    'button_color': 'Button Color',
    'button_text_color': 'Button Text Color',
  };
  static const sections = {
    'show_gallery': 'Gallery',
    'show_benefits': 'Benefits',
    'show_reviews': 'Reviews',
    'show_faq': 'FAQ',
    'show_delivery_info': 'Delivery info',
    'show_whatsapp_button': 'WhatsApp button',
  };
  static const maxBenefits = 8;
  static const maxFaq = 10;

  /// primary, secondary, background, text (the button has the primary one)
  static const _palettes = {
    'default': ['#E85D3D', '#1F7A5C', '#FFF9F2', '#232323'],
    'modern': ['#0F766E', '#2563EB', '#F0FDFA', '#134E4A'],
    'classic': ['#7C2D12', '#166534', '#FAFAF9', '#1C1917'],
    'minimal': ['#111827', '#64748B', '#FFFFFF', '#111827'],
    'bold': ['#DC2626', '#2563EB', '#FFF7ED', '#111827'],
  };
  static const _badges = {
    'default': 'Limited Offer',
    'modern': 'Trending Now',
    'classic': 'Premium Pick',
    'minimal': 'Simple Deal',
    'bold': 'Hot Offer',
  };

  /// Old pages have a number for the template.
  static String templateOf(dynamic value) => switch ('$value') {
    '1' => 'default',
    '2' => 'modern',
    '3' => 'classic',
    '4' => 'bold',
    final name => templates.containsKey(name) ? name : 'default',
  };

  static Map<String, dynamic> ofTemplate(String template) {
    final [primary, secondary, background, text] = _palettes[template]!;
    return {
      'theme': <String, dynamic>{
        'primary_color': primary,
        'secondary_color': secondary,
        'background_color': background,
        'text_color': text,
        'button_color': primary,
        'button_text_color': '#FFFFFF',
        'font_style': template == 'classic' ? 'elegant' : 'clean',
      },
      'layout': <String, dynamic>{
        'style': template == 'default' ? 'classic' : template,
        'hero_alignment': 'center',
        'image_position': 'top',
      },
      'hero': <String, dynamic>{
        'badge_text': _badges[template]!,
        'cta_text': 'Order Now',
        'subtitle': 'Best quality product at the best price',
      },
      'sections': <String, dynamic>{for (final key in sections.keys) key: true},
      'benefits': [
        'High quality product',
        'Fast delivery',
        'Cash on delivery available',
        'Easy replacement support',
      ],
      'faq': [
        {
          'question': 'Is cash on delivery available?',
          'answer': 'Yes, cash on delivery is available.',
        },
      ],
    };
  }

  /// #abc or #aabbcc as #AABBCC, or null.
  static String? color(dynamic value) {
    final hex = RegExp(
      r'^#?([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$',
    ).firstMatch('${value ?? ''}'.trim())?[1];
    if (hex == null) return null;
    final full = hex.length == 6
        ? hex
        : [for (final c in hex.split('')) c + c].join();
    return '#${full.toUpperCase()}';
  }

  /// [saved] as the server has it: a map, JSON text or nothing. Old designs
  /// have everything in one level.
  static Map<String, dynamic> read(dynamic saved, String template) {
    final base = ofTemplate(template);
    final settings = asMap(saved is String ? _decode(saved) : saved);
    Map<String, dynamic> part(String key) =>
        settings[key] is Map ? asMap(settings[key]) : settings;
    String one(Map<String, String> choices, dynamic value, dynamic other) =>
        choices.containsKey(value) ? value as String : '$other';

    final theme = part('theme');
    final layout = part('layout');
    final hero = part('hero');
    final shown = part('sections');
    final baseTheme = asMap(base['theme']);
    final baseLayout = asMap(base['layout']);
    final baseHero = asMap(base['hero']);
    return {
      'theme': <String, dynamic>{
        for (final key in colors.keys)
          key:
              color(
                theme[key] ??
                    switch (key) {
                      'secondary_color' => theme['accent_color'],
                      'button_color' => theme['primary_color'],
                      _ => null,
                    },
              ) ??
              baseTheme[key],
        'font_style': one(fonts, theme['font_style'], baseTheme['font_style']),
      },
      'layout': <String, dynamic>{
        'style': one(
          styles,
          layout['style'] ?? layout['button_style'],
          baseLayout['style'],
        ),
        'hero_alignment': one(
          alignments,
          layout['hero_alignment'],
          baseLayout['hero_alignment'],
        ),
        'image_position': one(
          imagePositions,
          layout['image_position'] ??
              switch (layout['hero_layout']) {
                'image_right' => 'right',
                'image_left' => 'left',
                _ => null,
              },
          baseLayout['image_position'],
        ),
      },
      'hero': <String, dynamic>{
        for (final key in baseHero.keys) key: '${hero[key] ?? baseHero[key]}',
      },
      'sections': <String, dynamic>{
        for (final key in sections.keys) key: shown[key] != false,
      },
      'benefits': _benefits(settings['benefits'] ?? base['benefits']),
      'faq': _faq(settings['faq'] ?? base['faq']),
    };
  }

  static dynamic _decode(String text) {
    try {
      return jsonDecode(text);
    } catch (_) {
      return null;
    }
  }

  static List<String> _benefits(dynamic value) => [
    if (value is List)
      for (final item in value)
        if ('${item ?? ''}'.trim().isNotEmpty) '$item'.trim(),
  ].take(maxBenefits).toList();

  static List<Map<String, String>> _faq(dynamic value) => [
    for (final row in asRows(value))
      if ('${row['question'] ?? ''}${row['answer'] ?? ''}'.trim().isNotEmpty)
        {
          'question': '${row['question'] ?? ''}'.trim(),
          'answer': '${row['answer'] ?? ''}'.trim(),
        },
  ].take(maxFaq).toList();
}
