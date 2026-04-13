import 'package:flutter/material.dart';

enum TranslationEnum {
  text,
  sign,
  voice,
}

extension TranslationEnumExtension on TranslationEnum {
  String get name {
    switch (this) {
      case TranslationEnum.text:
        return "نص";
      case TranslationEnum.sign:
        return "لغة الإشارة";
      case TranslationEnum.voice:
        return "صوت";
    }
  }

  // Primary icon representing the translation type
  IconData get primaryIcon {
    switch (this) {
      case TranslationEnum.text:
        return Icons.text_fields;
      case TranslationEnum.sign:
        return Icons.front_hand;
      case TranslationEnum.voice:
        return Icons.mic;
    }
  }

  // Secondary icon representing an alternative action or feature
  IconData get secondaryIcon {
    switch (this) {
      case TranslationEnum.text:
        return Icons.keyboard;
      case TranslationEnum.sign:
        return Icons.gesture;
      case TranslationEnum.voice:
        return Icons.record_voice_over;
    }
  }

  // Secondary descriptive text related to the translation
  String get secondaryText {
    switch (this) {
      case TranslationEnum.text:
        return "أدخل النص هنا";
      case TranslationEnum.sign:
        return "قم بإرفاق الصورة أو الفيديو";
      case TranslationEnum.voice:
        return "قم بتسجيل الصوت هنا";
    }
  }

  // Tertiary icon for an extra feature related to the translation type
  IconData get tertiaryIcon {
    switch (this) {
      case TranslationEnum.text:
        return Icons.translate;
      case TranslationEnum.sign:
        return Icons.image;
      case TranslationEnum.voice:
        return Icons.volume_up;
    }
  }

  // Tertiary descriptive text for an extra feature
  String get tertiaryText {
    switch (this) {
      case TranslationEnum.text:
        return "الترجمة النصية";
      case TranslationEnum.sign:
        return "الترجمة بلغة الإشارة";
      case TranslationEnum.voice:
        return "الترجمة الصوتية";
    }
  }
}
