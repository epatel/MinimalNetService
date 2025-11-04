import 'package:flutter/material.dart';
import 'package:bonsoir/bonsoir.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NetService Browser',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const BrowserPage(title: 'NetService Browser'),
    );
  }
}

class BrowserPage extends StatefulWidget {
  const BrowserPage({super.key, required this.title});

  final String title;

  @override
  State<BrowserPage> createState() => _BrowserPageState();
}

class _BrowserPageState extends State<BrowserPage> {
  BonsoirDiscovery? _discovery;
  String _receivedValue = 'Waiting for updates...';
  String _status = 'Searching for service...';
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _startDiscovery();
  }

  Future<void> _startDiscovery() async {
    try {
      _discovery = BonsoirDiscovery(type: '_test._tcp');
      await _discovery!.ready;

      _discovery!.eventStream!.listen((event) {
        if (event.type == BonsoirDiscoveryEventType.discoveryServiceFound) {
          setState(() {
            _status = 'Service found: ${event.service?.name}';
          });

          // Resolve the service to get attributes
          if (event.service != null) {
            _resolveService(event.service!);
          }
        } else if (event.type == BonsoirDiscoveryEventType.discoveryServiceResolved) {
          setState(() {
            _status = 'Service resolved: ${event.service?.name}';
          });

          // Get the TXT record value
          if (event.service?.attributes != null &&
              event.service!.attributes!.containsKey('value')) {
            setState(() {
              _receivedValue = event.service!.attributes!['value'] ?? 'No value';
              _isListening = true;
            });
          }
        } else if (event.type == BonsoirDiscoveryEventType.discoveryServiceLost) {
          setState(() {
            _status = 'Service lost';
            _receivedValue = 'Connection lost...';
            _isListening = false;
          });
        }
      });

      await _discovery!.start();

      setState(() {
        _status = 'Listening for "_test._tcp" services...';
      });
    } catch (e) {
      setState(() {
        _status = 'Error: $e';
      });
    }
  }

  Future<void> _resolveService(BonsoirService service) async {
    try {
      final resolveInstance = BonsoirDiscovery(type: '_test._tcp');
      await resolveInstance.ready;

      resolveInstance.eventStream!.listen((event) {
        if (event.type == BonsoirDiscoveryEventType.discoveryServiceResolved) {
          if (event.service?.name == 'My Test' &&
              event.service?.attributes != null &&
              event.service!.attributes!.containsKey('value')) {
            setState(() {
              _receivedValue = event.service!.attributes!['value'] ?? 'No value';
              _status = 'Receiving updates from: ${event.service!.name}';
              _isListening = true;
            });
          }
        }
      });

      service.resolve(resolveInstance.serviceResolver);
    } catch (e) {
      setState(() {
        _status = 'Resolve error: $e';
      });
    }
  }

  @override
  void dispose() {
    _discovery?.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _isListening ? Icons.wifi : Icons.wifi_off,
                size: 80,
                color: _isListening ? Colors.green : Colors.grey,
              ),
              const SizedBox(height: 40),
              Text(
                'Received Value:',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _receivedValue,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 40),
              Text(
                'Status: $_status',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Text(
                'Listening for service: "My Test"',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                'Service Type: _test._tcp',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
