<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg">
  <img src="assets/logo-light.svg" alt="SelectorAddress" height="72">
</picture>

# selectoraddress

Client Dart et Flutter pour SelectorAddress. Licence MIT. Pas encore de widget Flutter.

```dart
final client = SelectorAddressClient(
  baseUrl: Uri.parse('http://localhost:8080'),
  apiKey: 'VOTRE_CLE',
);
final communes = await client.fetchChildren(targetType: 'COMMUNE');
```

Vérification sans Dart sur l'hôte (PowerShell) :

```powershell
docker run --rm -v "${PWD}:/app" -w /app dart:stable sh -c "dart pub get && dart analyze"
```
