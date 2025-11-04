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
      title: 'NetService Publisher',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const PublisherPage(title: 'NetService Publisher'),
    );
  }
}

class PublisherPage extends StatefulWidget {
  const PublisherPage({super.key, required this.title});

  final String title;

  @override
  State<PublisherPage> createState() => _PublisherPageState();
}

class _PublisherPageState extends State<PublisherPage> {
  final TextEditingController _textController = TextEditingController();
  BonsoirBroadcast? _broadcast;
  bool _isPublishing = false;
  String _status = 'Not publishing';

  @override
  void initState() {
    super.initState();
    _startPublishing();
  }

  Future<void> _startPublishing() async {
    try {
      // Create service with initial TXT record
      final service = BonsoirService(
        name: 'My Test',
        type: '_test._tcp',
        port: 0,
        attributes: {
          'value': 'Initial',
        },
      );

      _broadcast = BonsoirBroadcast(service: service);
      await _broadcast!.ready;
      await _broadcast!.start();

      setState(() {
        _isPublishing = true;
        _status = 'Publishing service: My Test';
      });
    } catch (e) {
      setState(() {
        _status = 'Error: $e';
      });
    }
  }

  Future<void> _updateTxtRecord() async {
    if (_broadcast == null || !_isPublishing) {
      setState(() {
        _status = 'Service not publishing';
      });
      return;
    }

    try {
      // Stop current broadcast
      await _broadcast!.stop();

      // Create new service with updated TXT record
      final service = BonsoirService(
        name: 'My Test',
        type: '_test._tcp',
        port: 0,
        attributes: {
          'value': _textController.text.isEmpty ? 'Initial' : _textController.text,
        },
      );

      _broadcast = BonsoirBroadcast(service: service);
      await _broadcast!.ready;
      await _broadcast!.start();

      setState(() {
        _status = 'Updated TXT record: ${_textController.text}';
      });
    } catch (e) {
      setState(() {
        _status = 'Error updating: $e';
      });
    }
  }

  @override
  void dispose() {
    _broadcast?.stop();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Status: $_status',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _textController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Enter text to broadcast',
                hintText: 'Type something...',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isPublishing ? _updateTxtRecord : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              ),
              child: const Text('Update TXT Record'),
            ),
            const SizedBox(height: 20),
            Text(
              'Service Type: _test._tcp',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              'Service Name: My Test',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
