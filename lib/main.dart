import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'; 

void main() {
  runApp(const CupertinoClockApp());
}

class CupertinoClockApp extends StatelessWidget {
  const CupertinoClockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      title: 'Reloj Cupertino',
      debugShowCheckedModeBanner: false,
      home: MainTabController(),
    );
  }
}

class MainTabController extends StatelessWidget {
  const MainTabController({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.clock),
            label: 'Reloj',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.alarm),
            label: 'Alarma',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.timer),
            label: 'Cronómetro',
          ),
        ],
      ),
      tabBuilder: (BuildContext context, int index) {
        switch (index) {
          case 0:
            return CupertinoTabView(builder: (context) => const ClockView());
          case 1:
            return CupertinoTabView(builder: (context) => const AlarmView());
          case 2:
            return CupertinoTabView(builder: (context) => const StopwatchView());
          default:
            return CupertinoTabView(builder: (context) => const ClockView());
        }
      },
    );
  }
}

// --- Pestaña 1: Reloj ---
class ClockView extends StatefulWidget {
  const ClockView({super.key});

  @override
  State<ClockView> createState() => _ClockViewState();
}

class _ClockViewState extends State<ClockView> {
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _now = DateTime.now();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Reloj'),
      ),
      child: Center(
        child: Text(
          '${_now.hour.toString().padLeft(2, '0')}:'
          '${_now.minute.toString().padLeft(2, '0')}:'
          '${_now.second.toString().padLeft(2, '0')}',
          style: const TextStyle(
              fontSize: 60,
              fontWeight: FontWeight.w200,
              color: CupertinoColors.white),
        ),
      ),
    );
  }
}

// --- Pestaña 2: Alarma ---
class AlarmView extends StatefulWidget {
  const AlarmView({super.key});

  @override
  State<AlarmView> createState() => _AlarmViewState();
}

class _AlarmViewState extends State<AlarmView> {
  bool alarm1 = true;
  bool alarm2 = false;

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Alarmas'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.add),
          onPressed: () {},
        ),
      ),
      child: Column(
        children: [
          CupertinoListSection.insetGrouped(
            header: const Text('Horas'),
            children: [
              CupertinoListTile(
                title: const Text('07:00 AM - Despertar'),
                trailing: CupertinoSwitch(
                  value: alarm1,
                  onChanged: (bool value) {
                    setState(() {
                      alarm1 = value;
                    });
                  },
                ),
              ),
              CupertinoListTile(
                title: const Text('09:30 AM - Reunión'),
                trailing: CupertinoSwitch(
                  value: alarm2,
                  onChanged: (bool value) {
                    setState(() {
                      alarm2 = value;
                    });
                  },
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}

// --- Pestaña 3: Cronómetro ---
class StopwatchView extends StatefulWidget {
  const StopwatchView({super.key});

  @override
  State<StopwatchView> createState() => _StopwatchViewState();
}

class _StopwatchViewState extends State<StopwatchView> {
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;
  String _displayTime = '00:00:00.000';

  void _startStop() {
    if (_stopwatch.isRunning) {
      _stopwatch.stop();
      _timer?.cancel();
    } else {
      _stopwatch.start();
      _timer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
        if (mounted) {
          setState(() {
            _displayTime =
                '${_stopwatch.elapsed.inMinutes.toString().padLeft(2, '0')}:'
                '${(_stopwatch.elapsed.inSeconds % 60).toString().padLeft(2, '0')}:'
                '${(_stopwatch.elapsed.inMilliseconds % 1000).toString().padLeft(3, '0')}';
          });
        }
      });
    }
    setState(() {});
  }

  void _reset() {
    _stopwatch.reset();
    if (!_stopwatch.isRunning) {
      setState(() {
        _displayTime = '00:00:00.000';
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Cronómetro'),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _displayTime,
              style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w200,
                  color: CupertinoColors.white),
            ),
            if (_stopwatch.isRunning)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: CupertinoActivityIndicator(radius: 15),
              ),
            const SizedBox(height: 50),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                CupertinoButton(
                  child: const Text('Reset'),
                  onPressed: _reset,
                ),
                CupertinoButton.filled(
                  child: Text(_stopwatch.isRunning ? 'Parar' : 'Iniciar'),
                  onPressed: _startStop,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}