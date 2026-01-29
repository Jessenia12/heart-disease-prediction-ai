import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/prediction.dart';
import '../services/api_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final ApiService _apiService = ApiService();
  List<Prediction> _predictions = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final predictions = await _apiService.getHistory(limit: 10);
      setState(() {
        _predictions = predictions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Predicciones'),
        backgroundColor: Colors.red.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadHistory,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildError()
              : _predictions.isEmpty
                  ? const Center(child: Text('No hay predicciones'))
                  : _buildList(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadHistory,
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      itemCount: _predictions.length,
      itemBuilder: (context, index) {
        final pred = _predictions[index];
        final isPresence = pred.label == 'Presence';

        return Card(
          elevation: 6,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            leading: Icon(
              isPresence ? Icons.warning : Icons.check_circle,
              color: isPresence ? Colors.red : Colors.green,
              size: 36,
            ),
            title: Text(
              pred.label ?? 'Unknown',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isPresence ? Colors.red : Colors.green,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edad: ${pred.age} | Sexo: ${pred.sex == 1 ? "M" : "F"}',
                ),
                if (pred.timestamp != null)
                  Text(
                    DateFormat('dd/MM/yyyy HH:mm')
                        .format(pred.timestamp!),
                    style: const TextStyle(fontSize: 12),
                  ),
              ],
            ),
            trailing: pred.confidence != null
                ? Text(
                    '${(pred.confidence! * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }
}
