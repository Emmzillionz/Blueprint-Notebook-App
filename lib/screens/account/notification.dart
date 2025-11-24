import 'package:flutter/material.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontFamily: 'PolySans',
          ),
        ),
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          SafeArea(
            left: false,
            right: false,
            top: false,
            child: ListView(
              children: const [
                ListTileW(),
                ListTileW(),
                ListTileW(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ListTileW extends StatelessWidget {
  const ListTileW({
    super.key,

  });

  @override
  Widget build(BuildContext context) {
    return  ListTile(
      title:  Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Account activity',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,fontSize: 20
            ), ),
          Text('Just now',style:  Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.normal,fontSize: 15
          ),),
        ],
      ),
      subtitle:  Text(
        "Your prediction has been completed. Check it out on the home screen now",
        style:  Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.normal,fontSize: 15
        ),
      ),
      tileColor: Theme.of(context).cardColor,

    );
  }
}
