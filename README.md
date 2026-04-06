# Finanzas MX

Control financiero personal — PWA instalable desde el navegador.

## Funcionalidades

- Dashboard con capital total en tiempo real
- Gestión de tarjetas de crédito (Nu, Mercado Pago, Amex, BBVA, Santander)
- Registro de gastos e ingresos
- Simulador de quincena
- Semáforo de urgencia por fechas de corte y pago
- Historial de pagos por tarjeta
- Backup/restauración en CSV y JSON
- Modo oscuro, mobile-first (iPhone SE compatible)
- Funciona 100% offline con localStorage

## Requisitos

- Flutter SDK 3.x+
- Chrome (para pruebas locales)

## Desarrollo local

```bash
flutter run -d chrome
```

## Build para producción

```bash
flutter build web --base-href "/finanzas_mx/"
```

## Despliegue en GitHub Pages

1. Hacer build:
   ```bash
   flutter build web --base-href "/finanzas_mx/"
   ```

2. Copiar `build/web` a rama `gh-pages`:
   ```bash
   cd build/web
   git init
   git add -A
   git commit -m "Deploy"
   git push -f https://github.com/TU_USUARIO/finanzas_mx.git main:gh-pages
   ```

3. En GitHub: Settings > Pages > Source: `gh-pages` branch, root `/`

4. Acceder desde: `https://TU_USUARIO.github.io/finanzas_mx/`

## Instalar como app (PWA)

- **Android/Chrome**: Abrir la URL > menú de Chrome > "Instalar app" o "Agregar a pantalla de inicio"
- **iPhone/Safari**: Abrir la URL > compartir > "Agregar a pantalla de inicio"
- Una vez instalada, abre sin barra de navegador como app nativa
