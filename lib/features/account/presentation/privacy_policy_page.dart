import 'package:material_ui/material_ui.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Política de privacidad')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        Text(
          'Calculadora de Pan',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12),
        Text(
          'La aplicación guarda recetas, colecciones, cálculos y el perfil '
          'localmente para que sus funciones principales estén disponibles '
          'sin conexión. Si inicias sesión, esos datos se sincronizan con '
          'Firebase para habilitar el acceso entre dispositivos.',
        ),
        SizedBox(height: 20),
        _PolicySection(
          title: 'Datos del perfil',
          body:
              'El nombre y el número de celular se usan para completar el '
              'perfil. El celular también puede incluirse como crédito al '
              'compartir una receta, únicamente si activas esa opción. El '
              'nombre de la panadería y la fotografía son opcionales.',
        ),
        _PolicySection(
          title: 'Ubicación',
          body:
              'La ubicación se solicita únicamente cuando eliges etiquetar '
              'una receta. El permiso es opcional; si lo deniegas, puedes '
              'guardar y usar la receta normalmente. Cuando hay conexión, '
              'la ciudad o el sector pueden resolverse a partir de las '
              'coordenadas.',
        ),
        _PolicySection(
          title: 'Fotos y respaldos',
          body:
              'Las fotografías se guardan en el dispositivo y, si usas una '
              'cuenta, pueden subirse a Cloudinary para sincronizarse. Un '
              'respaldo solo se envía a Google Drive cuando eliges esa '
              'acción. Al compartir una receta, solo se envían los datos y '
              'créditos que seleccionaste.',
        ),
        _PolicySection(
          title: 'Eliminación',
          body:
              'Puedes solicitar la eliminación permanente de la cuenta en '
              'Cuenta. Tras reautenticarte, se eliminan los datos asociados '
              'en Firebase y las imágenes de Cloudinary, además de los datos '
              'locales y cachés de la aplicación.',
        ),
      ],
    ),
  );
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(body),
      ],
    ),
  );
}
