import 'package:flutter/material.dart';
import '../widgets/focus_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final buttons = [
      {'title': 'NOMINAS', 'route': '/nominas'},
      {'title': 'CLUBS', 'route': '/clubs'},
      {'title': 'FLYERS', 'route': '/flyers'},
    ];

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/fondo.jpeg', fit: BoxFit.cover),
          ),
          Container(color: Colors.black.withOpacity(0.5)),
          Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'NORTEÑOS POKER',
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: FocusTraversalGroup(
                    policy: ReadingOrderTraversalPolicy(),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 40,
                      runSpacing: 40,
                      children: List.generate(buttons.length, (i) {
                        final btn = buttons[i];
                        return FocusCard(
                          title: btn['title']!,
                          onPressed: () =>
                              Navigator.pushNamed(context, btn['route']!),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
