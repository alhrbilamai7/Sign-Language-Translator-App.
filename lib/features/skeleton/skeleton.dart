//t2 Core Packages Imports
import 'package:flutter/material.dart';

import '../Profile/presentation/pages/profile.screen.dart';

import '../sign language translator/presentation/pages/sign_language_translator.dart';

//t2 Dependencies Imports
//t3 Services
//t3 Models
//t1 Exports

class Skeleton extends StatefulWidget {
  //SECTION - Widget Arguments
  //!SECTION
  //
  const Skeleton({
    super.key,
  });

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> {
  //
  //SECTION - State Variables
  //t2 --Controllers
  //t2 --Controllers
  //
  //t2 --State
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const SignLanguageTranslator(),
    const ProfileScreen(),
  ];

  //t2 --State
  //
  //t2 --Constants
  //t2 --Constants
  //!SECTION

  //SECTION - Stateless functions
  //!SECTION

  //SECTION - Action Callbacks
  //!SECTION

  @override
  Widget build(BuildContext context) {
    //SECTION - Build Setup
    //t2 -Values
    //double w = MediaQuery.of(context).size.width;
    //double h = MediaQuery.of(context).size.height;
    //t2 -Values
    //
    //t2 -Widgets
    //t2 -Widgets
    //!SECTION

    //SECTION - Build Return
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        // backgroundColor: Theme.of(context).colorScheme.primary,
        type: BottomNavigationBarType.fixed,
        // selectedItemColor: Theme.of(context).colorScheme.onPrimary,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "المترجم"),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: "الحساب"),
        ],
      ),
    );
    //!SECTION
  }

  @override
  void dispose() {
    //SECTION - Disposable variables
    //!SECTION
    super.dispose();
  }
}
