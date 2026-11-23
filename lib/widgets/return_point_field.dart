import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

/// Drop this into the caregiver's "add / edit safe zone" screen.
///
/// The caregiver stands at the spot (front door, gate, ...) and taps
/// "Use my current location". The point must be inside the zone radius.
///
/// Usage:
/// ```dart
/// ReturnPointField(
///   zoneLat: _lat, zoneLng: _lng, zoneRadius: _radius,
///   initialLat: zone?.returnLat, initialLng: zone?.returnLng,
///   initialLabel: zone?.returnLabel,
///   onChanged: (lat, lng, label, valid) {
///     _returnLat = lat; _returnLng = lng; _returnLabel = label;
///     _returnValid = valid;           // block Save while this is false
///   },
/// )
/// ```
/// On save, build the model with returnLat / returnLng / returnLabel.
class ReturnPointField extends StatefulWidget {
  final double zoneLat;
  final double zoneLng;
  final double zoneRadius;
  final double? initialLat;
  final double? initialLng;
  final String? initialLabel;

  /// valid is false when a point is set but lies outside the zone radius.
  /// With no point set at all, valid is true (guidance uses the zone center).
  final void Function(double? lat, double? lng, String? label, bool valid)
      onChanged;

  const ReturnPointField({
    super.key,
    required this.zoneLat,
    required this.zoneLng,
    required this.zoneRadius,
    required this.onChanged,
    this.initialLat,
    this.initialLng,
    this.initialLabel,
  });

  @override
  State<ReturnPointField> createState() => _ReturnPointFieldState();
}

class _ReturnPointFieldState extends State<ReturnPointField> {
  double? _lat;
  double? _lng;
  late final TextEditingController _label;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _lat = widget.initialLat;
    _lng = widget.initialLng;
    _label = TextEditingController(text: widget.initialLabel ?? '');
  }

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  double? get _distanceFromCenter => (_lat == null || _lng == null)
      ? null
      : Geolocator.distanceBetween(
          widget.zoneLat, widget.zoneLng, _lat!, _lng!);

  bool get _valid {
    final d = _distanceFromCenter;
    return d == null || d <= widget.zoneRadius;
  }

  void _notify() {
    final text = _label.text.trim();
    widget.onChanged(_lat, _lng, text.isEmpty ? null : text, _valid);
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.best),
      );
      _lat = p.latitude;
      _lng = p.longitude;
    } catch (e) {
      _error = 'Could not get the current location. Check that GPS is on.';
    }
    if (!mounted) return;
    setState(() => _busy = false);
    _notify();
  }

  void _clear() {
    setState(() {
      _lat = null;
      _lng = null;
      _error = null;
    });
    _notify();
  }

  @override
  Widget build(BuildContext context) {
    final d = _distanceFromCenter;
    final outside = d != null && d > widget.zoneRadius;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Return point (where the patient is guided back to)',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        TextField(
          controller: _label,
          decoration: const InputDecoration(
            labelText: 'Name of the spot (e.g. Front door)',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => _notify(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _useCurrentLocation,
                icon: _busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.my_location),
                label: const Text('Use my current location'),
              ),
            ),
            if (_lat != null) ...[
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Remove return point',
                onPressed: _clear,
                icon: const Icon(Icons.close),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        if (_lat == null)
          const Text(
            'Stand at the spot first. If you skip this, the center of the '
            'zone is used.',
            style: TextStyle(fontSize: 12),
          )
        else if (outside)
          Text(
            'This spot is ${d.round()} m from the zone center, outside the '
            '${widget.zoneRadius.round()} m radius. Move closer or enlarge '
            'the zone.',
            style: const TextStyle(color: Colors.red, fontSize: 12),
          )
        else
          Text(
            'Saved: ${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)} '
            '(${d!.round()} m from the zone center)',
            style: const TextStyle(color: Colors.green, fontSize: 12),
          ),
        if (_error != null)
          Text(_error!,
              style: const TextStyle(color: Colors.red, fontSize: 12)),
      ],
    );
  }
}