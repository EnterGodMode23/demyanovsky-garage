import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/format.dart';
import '../../shared/widgets.dart';
import 'garage_cubit.dart';

const componentKinds = <String, String>{
  'filter': 'Фильтр',
  'oil': 'Масло',
  'brakes': 'Тормоза',
  'tires': 'Шины / диски',
  'battery': 'Аккумулятор',
  'suspension': 'Подвеска',
  'electronics': 'Электрика',
  'other': 'Другое',
};

class VehicleDetailScreen extends StatelessWidget {
  const VehicleDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<GarageCubit, GarageState>(
      builder: (context, state) {
        final vehicle = state.vehicle;
        final scheme = Theme.of(context).colorScheme;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.vehicleTitle),
            actions: [
              if (vehicle != null)
                IconButton(
                  tooltip: l10n.vehicleEditTitle,
                  onPressed: () =>
                      context.push('/vehicle/edit?id=${vehicle.id}'),
                  icon: const Icon(Icons.edit_outlined),
                ),
            ],
          ),
          body: vehicle == null
              ? EmptyState(
                  icon: Icons.directions_car_outlined,
                  title: 'Автомобиль не выбран',
                  message: 'Добавьте профиль автомобиля, чтобы хранить его характеристики и обслуживание.',
                  action: FilledButton.icon(
                    onPressed: () => context.push('/vehicle/edit'),
                    icon: const Icon(Icons.add),
                    label: const Text('Добавить автомобиль'),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
                  children: [
                    AppCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  vehicle.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall,
                                ),
                              ),
                              StatusPill(
                                label: '${vehicle.year}',
                                color: scheme.primary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${vehicle.make} ${vehicle.model}',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 16),
                          _SpecRow(
                            icon: Icons.settings_suggest_outlined,
                            label: 'Двигатель',
                            value: vehicle.engine,
                          ),
                          _SpecRow(
                            icon: Icons.account_tree_outlined,
                            label: 'Трансмиссия',
                            value: vehicle.transmission,
                          ),
                          _SpecRow(
                            icon: Icons.explore_outlined,
                            label: 'Привод',
                            value: vehicle.drivetrain,
                          ),
                          _SpecRow(
                            icon: Icons.fingerprint,
                            label: 'VIN',
                            value: vehicle.vin ?? 'не указан',
                          ),
                          if (vehicle.notes != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                vehicle.notes!,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(height: 1.4),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SectionHeader(
                      title: 'Пробег',
                      trailing: TextButton.icon(
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (_) => _AddOdometerDialog(
                            vehicleId: vehicle.id,
                            currentKm: state.odometer?.odometerKm,
                          ),
                        ),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Записать'),
                      ),
                    ),
                    AppCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Текущий одометр',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  formatOdometer(state.odometer?.odometerKm),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall,
                                ),
                                if (state.odometer != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Записано ${formatDateTime(state.odometer!.recordedAtUtcMs)}${state.odometer!.source == 'obd' ? ' · OBD' : ' · вручную'}',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Icon(
                            Icons.speed_outlined,
                            color: scheme.primary,
                            size: 32,
                          ),
                        ],
                      ),
                    ),
                    SectionHeader(
                      title: 'Узлы и обслуживание',
                      trailing: TextButton.icon(
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (_) => _AddComponentDialog(
                            vehicleId: vehicle.id,
                            currentOdometerKm: state.odometer?.odometerKm,
                          ),
                        ),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Добавить'),
                      ),
                    ),
                    if (state.components.isEmpty)
                      AppCard(
                        child: Row(
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Пока нет записей об узлах. Добавьте фильтры, масло, тормоза и другие детали с ценой и пробегом установки.',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      height: 1.35,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      for (final c in state.components)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ComponentCard(component: c),
                        ),
                  ],
                ),
        );
      },
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComponentCard extends StatelessWidget {
  const _ComponentCard({required this.component});

  final VehicleComponent component;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final details = <String>[
      if (component.installedOdometerKm != null)
        'установлен на ${formatOdometer(component.installedOdometerKm)}',
      if (component.installedAtUtcMs != null)
        formatDate(component.installedAtUtcMs!),
      if (component.costMinor != null) formatCostMinor(component.costMinor),
    ];
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: scheme.secondary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              Icons.build_outlined,
              size: 19,
              color: scheme.secondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        component.name,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    StatusPill(
                      label: componentKinds[component.kind] ?? component.kind,
                      color: scheme.onSurfaceVariant,
                      dense: true,
                    ),
                  ],
                ),
                if (component.details != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    component.details!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    details.join(' · '),
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
                if (component.note != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    component.note!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddOdometerDialog extends StatefulWidget {
  const _AddOdometerDialog({required this.vehicleId, this.currentKm});

  final int vehicleId;
  final int? currentKm;

  @override
  State<_AddOdometerDialog> createState() => _AddOdometerDialogState();
}

class _AddOdometerDialogState extends State<_AddOdometerDialog> {
  final _km = TextEditingController();
  final _note = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _km.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final km = int.tryParse(_km.text.trim());
    if (km == null || km < 0 || km > 3000000) {
      setState(
        () => _error = 'Введите корректный пробег в километрах (целое число).',
      );
      return;
    }
    if (widget.currentKm != null && km < widget.currentKm!) {
      setState(
        () => _error =
            'Новый пробег не может быть меньше текущего (${widget.currentKm} км).',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final ok = await context.read<GarageCubit>().addOdometer(
      vehicleId: widget.vehicleId,
      odometerKm: km,
      recordedAtUtcMs: DateTime.now().toUtc().millisecondsSinceEpoch,
      note: _note.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _saving = false;
        _error = 'Не удалось сохранить пробег.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Записать пробег'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _km,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Одометр, км',
              hintText: widget.currentKm == null
                  ? 'например, 443563'
                  : 'не меньше ${widget.currentKm}',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _note,
            decoration: const InputDecoration(
              labelText: 'Заметка (необязательно)',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Сохранить'),
        ),
      ],
    );
  }
}

class _AddComponentDialog extends StatefulWidget {
  const _AddComponentDialog({required this.vehicleId, this.currentOdometerKm});

  final int vehicleId;
  final int? currentOdometerKm;

  @override
  State<_AddComponentDialog> createState() => _AddComponentDialogState();
}

class _AddComponentDialogState extends State<_AddComponentDialog> {
  final _name = TextEditingController();
  final _details = TextEditingController();
  final _odometer = TextEditingController();
  final _cost = TextEditingController();
  final _note = TextEditingController();
  String _kind = 'filter';
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _details.dispose();
    _odometer.dispose();
    _cost.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Укажите название узла или детали.');
      return;
    }
    int? costMinor;
    final costText = _cost.text.trim().replaceAll(',', '.');
    if (costText.isNotEmpty) {
      final rub = double.tryParse(costText);
      if (rub == null || rub < 0) {
        setState(
          () => _error = 'Цена должна быть неотрицательным числом в рублях.',
        );
        return;
      }
      costMinor = (rub * 100).round();
    }
    int? odo;
    final odoText = _odometer.text.trim();
    if (odoText.isNotEmpty) {
      odo = int.tryParse(odoText);
      if (odo == null || odo < 0) {
        setState(
          () => _error = 'Пробег установки должен быть целым числом км.',
        );
        return;
      }
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final ok = await context.read<GarageCubit>().addComponent(
      vehicleId: widget.vehicleId,
      kind: _kind,
      name: name,
      details: _details.text,
      installedOdometerKm: odo,
      installedAtUtcMs: DateTime.now().toUtc().millisecondsSinceEpoch,
      costMinor: costMinor,
      note: _note.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _saving = false;
        _error = 'Не удалось сохранить запись.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Добавить узел'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _kind,
              decoration: const InputDecoration(labelText: 'Категория'),
              items: [
                for (final e in componentKinds.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() => _kind = v ?? 'other'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _name,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Название *',
                hintText: 'например, масляный фильтр',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _details,
              decoration: const InputDecoration(
                labelText: 'Артикул / характеристики',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _odometer,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Пробег установки, км',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _cost,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Цена, ₽'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _note,
              decoration: const InputDecoration(labelText: 'Заметка'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Сохранить'),
        ),
      ],
    );
  }
}
