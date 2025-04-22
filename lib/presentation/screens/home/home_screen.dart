import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:realstatemanager/confg/router/app_router.dart';

class HomeScreen extends StatelessWidget {
  static const String name = 'home_screen';

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(

      navigationBar: CupertinoNavigationBar(
        middle: Align(
          alignment: Alignment.centerLeft, 
          child: Text('FixFlats')
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () {},
              child: Icon(CupertinoIcons.person),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () {context.push('/config');},
              child: Icon(CupertinoIcons.settings),
            ),
          ],
        ),
      ),

      child: Center(
        child: Column(
        ),
      ),

    );
  }
}
