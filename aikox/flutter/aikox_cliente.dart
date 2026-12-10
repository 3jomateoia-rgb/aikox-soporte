// AIKOX: ventanas de la edicion "cliente" (solo recibir ayuda).
// aikox/aplicar_marca.py copia este archivo a flutter/lib/aikox/.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/desktop/pages/connection_page.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'aikox_marca.dart';

const _kNegro = Color(0xFF0A0A0A);
const _kAzul = Color(0xFF2563EB);
const _kFondo = Color(0xFFF3F5F9);
const _kTexto = Color(0xFF0F172A);
const _kGris = Color(0xFF475569);
const _kBorde = Color(0xFFE2E8F0);

const double kAikoxClienteAncho = 360.0;

/// Ventana principal del cliente. [avisos] son los avisos propios de
/// RustDesk que deben seguir apareciendo (contrasena predefinida, servicio,
/// boton Salir...).
Widget aikoxClientePane({
  required Key key,
  required List<Widget> avisos,
  VoidCallback? onEstado,
}) {
  return Container(
    key: key,
    color: _kFondo,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _cabecera(),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const _Datos(),
              const SizedBox(height: 12),
              _estado(onEstado),
              const SizedBox(height: 14),
              _paso(1, 'Llama a AIKOX y di tu código.'),
              _paso(2, 'Acepta la conexión cuando aparezca el aviso.'),
              _paso(3, 'Puedes cortar en cualquier momento.'),
            ],
          ),
        ),
        ...avisos,
        const SizedBox(height: 14),
        _pie(),
      ],
    ),
  );
}

Widget _cabecera() {
  return Container(
    color: _kNegro,
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/logo_dark.png', height: 38, fit: BoxFit.contain),
        const SizedBox(height: 12),
        Text.rich(
          TextSpan(
            style: const TextStyle(
                color: Color(0xFFE5E5E5), fontSize: 13.5, height: 1.45),
            children: const [
              TextSpan(text: 'Hola. Para que un técnico de AIKOX te ayude, dale el '),
              TextSpan(
                  text: 'código',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              TextSpan(text: ' que aparece aquí abajo.'),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Datos extends StatelessWidget {
  const _Datos({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<ServerModel>(builder: (context, model, child) {
      final verContrasena = model.approveMode != 'click' &&
          model.verificationMethod != kUsePermanentPassword;
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kBorde),
        ),
        padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _etiqueta('TU CÓDIGO DE SOPORTE'),
            Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: model.serverId,
                    builder: (context, value, child) => SelectableText(
                      value.text,
                      maxLines: 1,
                      style: const TextStyle(
                          color: _kAzul,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8),
                    ),
                  ),
                ),
                _boton(Icons.copy_rounded, 'Copiar el código',
                    () => _copiar(model.serverId.text)),
              ],
            ),
            if (verContrasena) ...[
              const Divider(height: 22, color: _kBorde),
              _etiqueta('CONTRASEÑA (SOLO SI TE LA PIDEN)'),
              Row(
                children: [
                  Expanded(
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: model.serverPasswd,
                      builder: (context, value, child) => SelectableText(
                        value.text,
                        maxLines: 1,
                        style: const TextStyle(
                            color: _kTexto,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5),
                      ),
                    ),
                  ),
                  _boton(Icons.copy_rounded, 'Copiar la contraseña',
                      () => _copiar(model.serverPasswd.text)),
                  _boton(Icons.refresh_rounded, 'Cambiar la contraseña',
                      () => bind.mainUpdateTemporaryPassword()),
                ],
              ),
            ],
          ],
        ),
      );
    });
  }
}

void _copiar(String texto) {
  Clipboard.setData(ClipboardData(text: texto));
  showToast(translate('Copied'));
}

Widget _etiqueta(String texto) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      texto,
      style: const TextStyle(
          color: _kGris,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.9),
    ),
  );
}

Widget _boton(IconData icono, String ayuda, VoidCallback onTap) {
  return Tooltip(
    message: ayuda,
    child: Padding(
      padding: const EdgeInsets.only(left: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: Icon(icono, size: 18, color: _kTexto),
        ),
      ),
    ),
  );
}

Widget _estado(VoidCallback? onEstado) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: _kBorde),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    child: OnlineStatusWidget(onSvcStatusChanged: onEstado),
  );
}

Widget _paso(int n, String texto) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
              color: Color(0xFFDBE6FD), shape: BoxShape.circle),
          child: Text('$n',
              style: const TextStyle(
                  color: Color(0xFF1E40AF),
                  fontSize: 12,
                  fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(texto,
              style: const TextStyle(color: Color(0xFF334155), fontSize: 13)),
        ),
      ],
    ),
  );
}

Widget _pie() {
  return Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: _kBorde)),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    child: Row(
      children: [
        const Icon(Icons.phone_rounded, size: 16, color: _kGris),
        const SizedBox(width: 6),
        const Text(kAikoxTelefono,
            style: TextStyle(
                color: _kTexto, fontSize: 13, fontWeight: FontWeight.w600)),
        const Spacer(),
        InkWell(
          onTap: () => launchUrl(Uri.parse(kAikoxIncidencias)),
          child: Text(kAikoxIncidenciasTexto,
              style: const TextStyle(
                  color: _kAzul,
                  fontSize: 13,
                  decoration: TextDecoration.underline)),
        ),
      ],
    ),
  );
}

/// Ventana de conexion del cliente (connection manager): aviso bajo la
/// cabecera mientras la conexion no esta aceptada.
Widget aikoxAvisoPeticion() {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 5.0),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: const Color(0xFFEFF4FF),
      borderRadius: BorderRadius.circular(10),
    ),
    child: const Text(
      'Un técnico quiere conectarse a tu equipo. Pulsa «Aceptar» solo si has pedido ayuda a AIKOX.',
      style: TextStyle(color: Color(0xFF1E3A8A), fontSize: 12.5, height: 1.35),
    ),
  );
}
