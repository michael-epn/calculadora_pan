import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class RecipeLocation {
  const RecipeLocation({
    required this.latitude,
    required this.longitude,
    this.locationName,
    this.warning,
  });

  final double? latitude;
  final double? longitude;
  final String? locationName;
  final String? warning;
}

class RecipeLocationService {
  final Geocoding _geocoding = Geocoding();

  Future<RecipeLocation?> capture() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const RecipeLocation(
          latitude: null,
          longitude: null,
          warning: 'La ubicación está desactivada. Puedes guardar la receta sin ella.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever ||
          permission == LocationPermission.unableToDetermine) {
        return const RecipeLocation(
          latitude: null,
          longitude: null,
          warning: 'No se concedió el permiso. Puedes guardar la receta sin ubicación.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      try {
        final placemarks = await _geocoding
            .placemarkFromCoordinates(position.latitude, position.longitude)
            .timeout(const Duration(seconds: 4));
        final locationName = _formatPlacemark(placemarks);
        return RecipeLocation(
          latitude: position.latitude,
          longitude: position.longitude,
          locationName: locationName,
          warning: locationName == null
              ? 'Se guardaron las coordenadas, pero no se pudo resolver el sector.'
              : null,
        );
      } on Exception {
        return RecipeLocation(
          latitude: position.latitude,
          longitude: position.longitude,
          warning:
              'Se guardaron las coordenadas, pero no se pudo resolver el sector. '
              'La geocodificación puede requerir conexión.',
        );
      }
    } on Exception {
      return const RecipeLocation(
        latitude: null,
        longitude: null,
        warning: 'No se pudo obtener la ubicación. Puedes guardar la receta sin ella.',
      );
    }
  }

  String? _formatPlacemark(List<Placemark> placemarks) {
    if (placemarks.isEmpty) return null;
    final placemark = placemarks.first;
    final parts =
        [
              placemark.subLocality,
              placemark.locality,
              placemark.administrativeArea,
            ]
            .whereType<String>()
            .map((part) => part.trim())
            .where((part) => part.isNotEmpty);
    final uniqueParts = parts.toSet().toList();
    return uniqueParts.isEmpty ? null : uniqueParts.join(', ');
  }
}
