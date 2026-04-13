import 'package:flutter/material.dart';

import '../../../../Data/Model/translation_enum.dart';

class LanguageSelector extends StatefulWidget {
  final TranslationEnum fromTranslation;
  final TranslationEnum toTranslation;

  const LanguageSelector(
      {super.key, required this.toTranslation, required this.fromTranslation});

  @override
  LanguageSelectorState createState() => LanguageSelectorState();
}

class LanguageSelectorState extends State<LanguageSelector> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("من",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 5),
          DropdownButtonFormField<TranslationEnum>(
            value: widget.fromTranslation,
            isExpanded: true,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[200],
            ),
            items: TranslationEnum.values
                .map((e) => DropdownMenuItem(
              value: e,
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  e.name,
                  style: TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ))
                .toList(),
            selectedItemBuilder: (BuildContext context) {
              return TranslationEnum.values.map<Widget>((e) {
                return Align(
                  alignment: Alignment.centerRight,
                  child: Text(e.name,
                      style: TextStyle(
                          fontSize: 16,
                          color: Colors.black,
                          fontWeight: FontWeight.bold)),
                );
              }).toList();
            },
            onChanged: null,
          ),
          SizedBox(height: 10),
          Text(
            "إلى",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 5),
          DropdownButtonFormField<TranslationEnum>(
            value: widget.toTranslation,
            isExpanded: true,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.blue,
            ),
            items: TranslationEnum.values
                .map((e) => DropdownMenuItem(
              value: e,
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  e.name,
                  style: TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ))
                .toList(),
            selectedItemBuilder: (BuildContext context) {
              return TranslationEnum.values.map<Widget>((e) {
                return Align(
                  alignment: Alignment.centerRight,
                  child: Text(e.name,
                      style: TextStyle(
                          fontSize: 16,
                          color: Colors.black,
                          fontWeight: FontWeight.bold)),
                );
              }).toList();
            },
            onChanged: null,
          ),
        ],
      ),
    );
  }
}
