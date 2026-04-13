import 'package:flutter/material.dart';
import 'package:sign_language_2/features/sign%20language%20translator/presentation/pages/translation_page.dart';

import '../../../../Data/Model/translation_enum.dart';

class SignLanguageTranslator extends StatelessWidget {
  const SignLanguageTranslator({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("مترجم لغة الإشارة"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          SizedBox(
            width: 200,
            height: 100,
            child: Image.asset(
              'assets/images/banner.png',
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(height: 20),
          _buildTranslationButton(
              context,
              "من نص إلى لغة الإشارة",
              TranslationPage(
                fromTranslation: TranslationEnum.text,
                toTranslation: TranslationEnum.sign,
              )),
          _buildTranslationButton(
            context,
            "من صوت إلى لغة الإشارة",
            TranslationPage(
              fromTranslation: TranslationEnum.voice,
              toTranslation: TranslationEnum.sign,
            ),
          ),
          _buildTranslationButton(
            context,
            "من لغة الإشارة إلى صوت",
            TranslationPage(
              fromTranslation: TranslationEnum.sign,
              toTranslation: TranslationEnum.voice,
            ),
          ),
          _buildTranslationButton(
            context,
            "من لغة الإشارة إلى نص",
            TranslationPage(
              fromTranslation: TranslationEnum.sign,
              toTranslation: TranslationEnum.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTranslationButton(
      BuildContext context, String text, Widget page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => page),
          );
        },
        child: Container(
          width: double.infinity,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 5,
                spreadRadius: 1,
                offset: Offset(0, 3),
              )
            ],
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
