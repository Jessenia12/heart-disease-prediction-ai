import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../models/prediction.dart';
import '../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  Map<String, dynamic>? _result;

  final _ageController = TextEditingController();
  final _bpController = TextEditingController();
  final _cholesterolController = TextEditingController();
  final _maxHrController = TextEditingController();
  final _stDepressionController = TextEditingController();

  int _sex = 1;
  int _chestPainType = 1;
  int _fbsOver120 = 0;
  int _ekgResults = 0;
  int _exerciseAngina = 0;
  int _slopeOfSt = 0;
  int _numberOfVesselsFluro = 0;
  int _thallium = 1;

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final prediction = Prediction(
        age: int.parse(_ageController.text),
        sex: _sex,
        chestPainType: _chestPainType,
        bp: int.parse(_bpController.text),
        cholesterol: int.parse(_cholesterolController.text),
        fbsOver120: _fbsOver120,
        ekgResults: _ekgResults,
        maxHr: int.parse(_maxHrController.text),
        exerciseAngina: _exerciseAngina,
        stDepression: double.parse(_stDepressionController.text),
        slopeOfSt: _slopeOfSt,
        numberOfVesselsFluro: _numberOfVesselsFluro,
        thallium: _thallium,
      );

      final result = await _apiService.predict(prediction);

      setState(() {
        _result = result;
        _isLoading = false;
      });

      _showResult();
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _showResult() {
    final isPresence = _result!['label'] == 'Presence';

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Resultado",
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, __, ___) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 25,
                    color: Colors.black26,
                  )
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Pulse(
                    infinite: true,
                    child: Icon(
                      isPresence
                          ? Icons.favorite
                          : Icons.favorite_border,
                      size: 90,
                      color:
                          isPresence ? Colors.red : Colors.green,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _result!['label'],
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Confianza ${( _result!['confidence'] * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: () =>
                        Navigator.pop(context),
                    child: const Text('Cerrar'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            ),
          ),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              titlePadding:
                  const EdgeInsets.only(bottom: 16),
              title: const Text(
                'Heart AI',
                style: TextStyle(
                    fontWeight: FontWeight.bold),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.red.shade700,
                      Colors.red.shade400
                    ],
                  ),
                ),
                child: Center(
                  child: Pulse(
                    infinite: true,
                    duration:
                        const Duration(milliseconds: 1200),
                    child: const Icon(
                      Icons.favorite,
                      color: Colors.white,
                      size: 100,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: FadeInUp(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _card(_field('Edad', _ageController)),
                      _card(_dropdownSexo()),
                      _card(_dropdownChestPain()),
                      _card(_field(
                          'Presión arterial', _bpController)),
                      _card(_field(
                          'Colesterol', _cholesterolController)),
                      _card(_dropdownFbs()),
                      _card(_field(
                          'Frecuencia cardiaca máxima',
                          _maxHrController)),
                      _card(_dropdownExerciseAngina()),
                      _card(_field(
                          'Depresión ST', _stDepressionController)),
                      _card(_dropdownSlope()),
                      _card(_dropdownVessels()),
                      _card(_dropdownThallium()),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.analytics),
                        label: const Text(
                          'ANALIZAR',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding:
                              const EdgeInsets.symmetric(
                                  horizontal: 60,
                                  vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(25),
                          ),
                        ),
                        onPressed: _submitForm,
                      ),
                      if (_isLoading)
                        const Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(Widget child) => Card(
        elevation: 8,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      );

  Widget _field(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label),
      validator: (v) =>
          v == null || v.isEmpty ? 'Campo requerido' : null,
    );
  }

  Widget _dropdownSexo() {
    return DropdownButtonFormField<int>(
      value: _sex,
      decoration: const InputDecoration(labelText: 'Sexo'),
      items: const [
        DropdownMenuItem(value: 0, child: Text('Femenino')),
        DropdownMenuItem(value: 1, child: Text('Masculino')),
      ],
      onChanged: (v) => setState(() => _sex = v!),
    );
  }

  Widget _dropdownChestPain() {
    return DropdownButtonFormField<int>(
      value: _chestPainType,
      decoration:
          const InputDecoration(labelText: 'Tipo de dolor torácico'),
      items: const [
        DropdownMenuItem(value: 1, child: Text('Angina típica')),
        DropdownMenuItem(value: 2, child: Text('Angina atípica')),
        DropdownMenuItem(value: 3, child: Text('Dolor no anginoso')),
        DropdownMenuItem(value: 4, child: Text('Asintomático')),
      ],
      onChanged: (v) =>
          setState(() => _chestPainType = v!),
    );
  }

  Widget _dropdownExerciseAngina() {
    return DropdownButtonFormField<int>(
      value: _exerciseAngina,
      decoration:
          const InputDecoration(labelText: 'Angina por ejercicio'),
      items: const [
        DropdownMenuItem(value: 0, child: Text('No')),
        DropdownMenuItem(value: 1, child: Text('Sí')),
      ],
      onChanged: (v) =>
          setState(() => _exerciseAngina = v!),
    );
  }

  Widget _dropdownFbs() {
    return DropdownButtonFormField<int>(
      value: _fbsOver120,
      decoration:
          const InputDecoration(labelText: 'Glucosa > 120'),
      items: const [
        DropdownMenuItem(value: 0, child: Text('No')),
        DropdownMenuItem(value: 1, child: Text('Sí')),
      ],
      onChanged: (v) =>
          setState(() => _fbsOver120 = v!),
    );
  }

  Widget _dropdownSlope() {
    return DropdownButtonFormField<int>(
      value: _slopeOfSt,
      decoration:
          const InputDecoration(labelText: 'Pendiente ST'),
      items: const [
        DropdownMenuItem(value: 0, child: Text('Ascendente')),
        DropdownMenuItem(value: 1, child: Text('Plana')),
        DropdownMenuItem(value: 2, child: Text('Descendente')),
      ],
      onChanged: (v) =>
          setState(() => _slopeOfSt = v!),
    );
  }

  Widget _dropdownVessels() {
    return DropdownButtonFormField<int>(
      value: _numberOfVesselsFluro,
      decoration:
          const InputDecoration(labelText: 'Número de vasos'),
      items: const [
        DropdownMenuItem(value: 0, child: Text('0')),
        DropdownMenuItem(value: 1, child: Text('1')),
        DropdownMenuItem(value: 2, child: Text('2')),
        DropdownMenuItem(value: 3, child: Text('3')),
      ],
      onChanged: (v) =>
          setState(() => _numberOfVesselsFluro = v!),
    );
  }

  Widget _dropdownThallium() {
    return DropdownButtonFormField<int>(
      value: _thallium,
      decoration:
          const InputDecoration(labelText: 'Thallium'),
      items: const [
        DropdownMenuItem(value: 1, child: Text('Normal')),
        DropdownMenuItem(value: 2, child: Text('Defecto fijo')),
        DropdownMenuItem(value: 3, child: Text('Defecto reversible')),
      ],
      onChanged: (v) =>
          setState(() => _thallium = v!),
    );
  }
}
