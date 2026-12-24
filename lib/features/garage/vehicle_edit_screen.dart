import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/dependencies.dart';
import '../../core/database/app_database.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets.dart';
import 'garage_cubit.dart';

class VehicleEditScreen extends StatefulWidget {
  const VehicleEditScreen({super.key, this.vehicleId});

  final int? vehicleId;

  @override
  State<VehicleEditScreen> createState() => _VehicleEditScreenState();
}

class _VehicleEditScreenState extends State<VehicleEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController();
  final _engine = TextEditingController();
  final _transmission = TextEditingController();
  final _drivetrain = TextEditingController();
  final _vin = TextEditingController();
  final _notes = TextEditingController();

  late Future<Vehicle?> _loading;
  bool _saving = false;
  bool _prefilled = false;

  @override
  void initState() {
    super.initState();
    final db = context.read<AppDependencies>().db;
    final id = widget.vehicleId;
    _loading = id == null ? Future<Vehicle?>.value(null) : db.vehicle(id);
    _loading.then((vehicle) {
      if (!mounted || vehicle == null) return;
      _prefill(vehicle);
    });
  }

  void _prefill(Vehicle v) {
    if (_prefilled) return;
    _prefilled = true;
    _name.text = v.name;
    _make.text = v.make;
    _model.text = v.model;
    _year.text = '${v.year}';
    _engine.text = v.engine;
    _transmission.text = v.transmission;
    _drivetrain.text = v.drivetrain;
    _vin.text = v.vin ?? '';
    _notes.text = v.notes ?? '';
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _make,
      _model,
      _year,
      _engine,
      _transmission,
      _drivetrain,
      _vin,
      _notes,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false) || _saving) return;
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final id = await context.read<GarageCubit>().saveVehicle(
      VehicleDraft(
        name: _name.text,
        make: _make.text,
        model: _model.text,
        year: int.parse(_year.text.trim()),
        engine: _engine.text,
        transmission: _transmission.text,
        drivetrain: _drivetrain.text,
        vin: _vin.text,
        notes: _notes.text,
      ),
      id: widget.vehicleId,
    );
    if (!mounted) return;
    if (id != null) {
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text('${l10n.commonSave}: ${_name.text.trim()}')),
      );
    } else {
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('Не удалось сохранить автомобиль')),
      );
    }
  }

  String? _required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? 'Укажите: $label' : null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.vehicleId == null ? 'Новый автомобиль' : l10n.vehicleEditTitle,
        ),
      ),
      body: FutureBuilder<Vehicle?>(
        future: _loading,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          if (widget.vehicleId != null && snapshot.data == null) {
            return const EmptyState(
              icon: Icons.search_off,
              title: 'Автомобиль не найден',
              message: 'Возможно, профиль был удалён при сбросе данных.',
            );
          }
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              children: [
                const InfoBanner(
                  icon: Icons.lock_outline,
                  message: 'Данные профиля хранятся только на этом устройстве и не отправляются в сеть.',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Название профиля *',
                    hintText: 'например, BMW 325i E90',
                  ),
                  validator: (v) => _required(v, 'название'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _make,
                        decoration: const InputDecoration(labelText: 'Марка *'),
                        validator: (v) => _required(v, 'марку'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _model,
                        decoration: const InputDecoration(
                          labelText: 'Модель *',
                        ),
                        validator: (v) => _required(v, 'модель'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _year,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Год выпуска *'),
                  validator: (v) {
                    final y = int.tryParse(v?.trim() ?? '');
                    if (y == null || y < 1900 || y > 2100) {
                      return 'Год: 1900–2100';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _engine,
                  decoration: const InputDecoration(
                    labelText: 'Двигатель *',
                    hintText: 'N52B25AF, 2.5 л, бензин',
                  ),
                  validator: (v) => _required(v, 'двигатель'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _transmission,
                  decoration: const InputDecoration(
                    labelText: 'Коробка передач *',
                    hintText: '6-МКПП',
                  ),
                  validator: (v) => _required(v, 'коробку передач'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _drivetrain,
                  decoration: const InputDecoration(
                    labelText: 'Привод *',
                    hintText: 'задний',
                  ),
                  validator: (v) => _required(v, 'привод'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _vin,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 17,
                  decoration: const InputDecoration(
                    labelText: 'VIN (необязательно)',
                    counterText: '',
                  ),
                  validator: (v) {
                    final s = v?.trim() ?? '';
                    if (s.isEmpty) return null;
                    if (!RegExp(r'^[A-HJ-NPR-Z0-9]{17}$')
                        .hasMatch(s.toUpperCase())) {
                      return 'VIN: 17 символов, без I, O, Q';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notes,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Заметки',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(l10n.commonSave),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
