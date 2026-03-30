// Example usage of CustomAppBar widget
// This file demonstrates different ways to use the CustomAppBar

import 'package:flutter/material.dart';
import 'package:zkutz_barber/core/widgets/custom_app_bar.dart';
import 'package:zkutz_barber/core/themes/themes.dart';

class CustomAppBarExamples {
  // Example 1: Basic primary app bar with back button
  static PreferredSizeWidget basicPrimary() {
    return CustomAppBarStyles.primary(
      title: 'Create Shop Profile',
      showBackButton: true,
    );
  }

  // Example 2: App bar without back button
  static PreferredSizeWidget noBackButton() {
    return CustomAppBarStyles.primary(
      title: 'Home Screen',
      showBackButton: false,
    );
  }

  // Example 3: App bar with custom actions
  static PreferredSizeWidget withActions() {
    return CustomAppBarStyles.primary(
      title: 'Settings',
      showBackButton: true,
      actions: [
        IconButton(icon: Icon(Icons.search), onPressed: () {}),
        IconButton(icon: Icon(Icons.more_vert), onPressed: () {}),
      ],
    );
  }

  // Example 4: Light theme app bar
  static PreferredSizeWidget lightTheme() {
    return CustomAppBarStyles.light(title: 'Profile', showBackButton: true);
  }

  // Example 5: Transparent app bar
  static PreferredSizeWidget transparent() {
    return CustomAppBarStyles.transparent(
      title: 'Overlay Screen',
      showBackButton: true,
    );
  }

  // Example 6: Custom colored app bar
  static PreferredSizeWidget customColored() {
    return CustomAppBarStyles.colored(
      title: 'Custom Color',
      backgroundColor: Colors.blue,
      showBackButton: true,
    );
  }

  // Example 7: Fully customized app bar
  static PreferredSizeWidget fullyCustomized() {
    return CustomAppBar(
      title: 'Fully Custom',
      showBackButton: true,
      backgroundColor: AppColors.completed,
      titleColor: Colors.black,
      iconColor: Colors.black,
      elevation: 4,
      centerTitle: true,
      titleFontSize: 20,
      actions: [IconButton(icon: Icon(Icons.favorite), onPressed: () {})],
    );
  }

  // Example 8: App bar with custom back button action
  static PreferredSizeWidget customBackAction() {
    return CustomAppBarStyles.primary(
      title: 'Custom Back',
      showBackButton: true,
      onBackPressed: () {
        // Custom back button logic
        print('Custom back button pressed');
      },
    );
  }

  // Example 9: App bar with custom leading widget
  static PreferredSizeWidget customLeading() {
    return CustomAppBar(
      title: 'Custom Leading',
      showBackButton: false, // Disable default back button
      leading: IconButton(
        icon: Icon(Icons.menu),
        onPressed: () {
          // Open drawer or custom action
        },
      ),
    );
  }

  // Example 10: Advanced app bar with bottom widget
  static PreferredSizeWidget withBottomWidget() {
    return CustomAppBarAdvanced(
      title: 'Advanced AppBar',
      showBackButton: true,
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(50),
        child: SizedBox(
          height: 50,
          child: TabBar(tabs: [Tab(text: 'Tab 1'), Tab(text: 'Tab 2')]),
        ),
      ),
    );
  }
}

// Usage examples in actual screens:

class ExampleScreen1 extends StatelessWidget {
  const ExampleScreen1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarStyles.primary(
        title: 'Example Screen',
        showBackButton: true,
      ),
      body: Center(child: Text('Content goes here')),
    );
  }
}

class ExampleScreen2 extends StatelessWidget {
  const ExampleScreen2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarStyles.light(
        title: 'Light Theme',
        showBackButton: false,
        actions: [
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              // Settings action
            },
          ),
        ],
      ),
      body: Center(child: Text('Light themed content')),
    );
  }
}

class ExampleScreen3 extends StatelessWidget {
  const ExampleScreen3({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Fully Custom',
        showBackButton: true,
        backgroundColor: Colors.purple,
        titleColor: Colors.white,
        iconColor: Colors.white,
        elevation: 2,
        onBackPressed: () {
          // Custom back logic
          Navigator.pop(context);
        },
        actions: [
          IconButton(
            icon: Icon(Icons.share),
            onPressed: () {
              // Share action
            },
          ),
        ],
      ),
      body: Center(child: Text('Fully customized app bar')),
    );
  }
}
