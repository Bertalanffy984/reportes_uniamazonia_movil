import 'package:flutter/material.dart';
import '../../widgets/widgetsGenerales/contenido_app_bar.dart';
import '../../widgets/widgetsAuth/boton_azul.dart';
import '../../widgets/widgetsAuth/logo_aplicacion.dart';
import '../../widgets/widgetsBienvenida/texto_decorado.dart';
import '../../widgets/widgetsNotificaciones/notificaciones.dart';

class Bienvenida extends StatelessWidget {
  const Bienvenida({super.key});

  @override
  Widget build(BuildContext context) {
    return (Scaffold(
      appBar: AppBar(
        title: Row(children: [ContenidoAppBar()]),
        actions: const [Notificaciones()],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 30),
          child: Column(children: listContenidoBody(context)),
        ),
      ),
    ));
  }

    List<Widget> listContenidoBody(BuildContext context) {
    return ([
      const LogoAutenticacion(altura: 0.37, ancho: 0.5, padding: 0),
      RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          children: [
            TextSpan(
              text: 'Reporta y haz que tu voz se escuche en la ',
              style: TextoDecorado.textoTituloBienvenida,
            ),
            TextSpan(text: 'UDLA', style: TextoDecorado.textoTituloUdla),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Text(
        "Reporta las incidencias que observes en la universidad y contribuye a que puedan resolverse. Aquí tu voz siempre cuenta. ¡Reporta ya!",
        style: TextoDecorado.textoDescricpcionBienvenida,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 30),
      BotonAzul(
        text: 'Ver reportes',
        onPressed: () => (Navigator.pushNamed(context, '/reportes')),
      ),
    ]);
  }
}
