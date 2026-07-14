// =====================================================================
// privacy_policy_sheet.dart
// Modal (bottom sheet) con la política de privacidad completa.
//
// IMPORTANTE: el texto de abajo es un PLACEHOLDER de ejemplo. Antes de
// publicar la app de verdad, reemplázalo con tu política de privacidad
// real (idealmente redactada o revisada por alguien con conocimiento
// legal, ya que esto es una app de salud y maneja datos sensibles:
// signos vitales, ubicación, contactos de emergencia).
// =====================================================================

import 'package:flutter/material.dart';
import '../theme/smartcare_theme.dart';

Future<void> mostrarPoliticaDePrivacidad(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.superficie,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, controlDeScroll) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.skeletonBase,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Política de Privacidad', style: AppTextStyles.titulo.copyWith(fontSize: 20)),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    controller: controlDeScroll,
                    child: Text(
                      _textoPoliticaPlaceholder,
                      style: AppTextStyles.cuerpo.copyWith(height: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.acento,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.boton),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('Cerrar', style: AppTextStyles.botonPrimario),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

const _textoPoliticaPlaceholder = '''
POLÍTICA DE PRIVACIDAD DE SMARTCARE

Fecha de entrada en vigor: 12 de julio de 2026

SmartCare (en adelante, "la Aplicación") es una plataforma de monitoreo de salud y seguridad personal desarrollada y operada por [Nombre de la empresa], con domicilio en [Dirección completa] y CIF [Número]. La presente Política de Privacidad regula el tratamiento de los datos personales que los usuarios proporcionan a través de la Aplicación, en cumplimiento del Reglamento (UE) 2016/679 (GDPR) y la Ley Orgánica 3/2018 de Protección de Datos Personales y Garantía de los Derechos Digitales.

1. RESPONSABLE DEL TRATAMIENTO

El responsable del tratamiento de sus datos personales es [Nombre de la empresa], con los datos de contacto indicados anteriormente. Para cualquier cuestión relativa a esta política o al ejercicio de sus derechos, puede dirigirse a la dirección de correo electrónico: privacidad@smartcare.com.

2. DATOS RECOPILADOS Y FINALIDADES

La Aplicación recopila y procesa las siguientes categorías de datos personales, exclusivamente para las finalidades que se detallan:

  a) Datos de salud: frecuencia cardíaca, saturación de oxígeno, temperatura corporal y eventos de caída, capturados a través del dispositivo wearable (pulsera inteligente). Estos datos se procesan para mostrar métricas en tiempo real, generar alertas automáticas ante anomalías y ofrecer estadísticas de evolución. La base legal para este tratamiento es la ejecución de un contrato (prestación del servicio de monitoreo) y el consentimiento explícito del usuario para datos de salud.

  b) Datos de localización: coordenadas GPS obtenidas únicamente cuando se activa un evento de emergencia (caída detectada o pulsación manual del botón de pánico). La ubicación se utiliza para comunicar su posición a los contactos de emergencia designados. No se realiza un seguimiento continuo ni se almacena historial de ubicación fuera de los eventos. La base legal es el interés vital del usuario o de terceros, así como el consentimiento otorgado en el momento del evento.

  c) Datos de identificación y cuenta: nombre, dirección de correo electrónico y contraseña (almacenada con cifrado hash y sal, nunca en texto plano). Estos datos son necesarios para la autenticación, la sincronización entre dispositivos y la gestión de preferencias. La base legal es la ejecución del contrato de servicios.

  d) Contactos de emergencia: nombre y número de teléfono de las personas que el usuario designe para recibir alertas. Estos datos solo se utilizan para enviar notificaciones en situaciones críticas. La base legal es el consentimiento explícito del usuario y la protección de su interés vital.

3. CESIONES Y TRANSFERENCIAS DE DATOS

SmartCare no vende, alquila ni comercializa sus datos personales. Los datos de salud y ubicación solo serán comunicados a los contactos de emergencia que usted haya autorizado previamente. Asimismo, podrían ser comunicados a autoridades sanitarias o fuerzas de seguridad cuando así lo exija una ley o un mandato judicial.

No se realizan transferencias internacionales de datos fuera del Espacio Económico Europeo, salvo que se garantice un nivel de protección adecuado mediante cláusulas contractuales tipo u otros mecanismos legales.

4. PLAZO DE CONSERVACIÓN

Los datos se conservarán mientras la cuenta del usuario esté activa y, tras su cancelación, se mantendrán bloqueados durante los plazos legales de prescripción de responsabilidades (generalmente 5 años). Una vez transcurridos, serán eliminados definitivamente.

5. SEGURIDAD DE LOS DATOS

Se aplican medidas técnicas y organizativas apropiadas para garantizar un nivel de seguridad adecuado al riesgo, incluyendo cifrado de comunicaciones (TLS), almacenamiento en servidores con acceso restringido y controles de acceso basados en roles. Además, se realizan auditorías periódicas para verificar la eficacia de dichas medidas.

6. DERECHOS DE LOS USUARIOS

Usted tiene derecho a:

  - Acceder a sus datos personales.
  - Rectificar datos inexactos o incompletos.
  - Suprimir sus datos personales ("derecho al olvido"), salvo que sea necesario conservarlos para el cumplimiento de una obligación legal.
  - Limitar el tratamiento de sus datos.
  - Oponerse al tratamiento, en cuyo caso dejaremos de tratar sus datos salvo motivos legítimos imperiosos.
  - Portabilidad de los datos, para recibirlos en un formato estructurado de uso común.
  - Retirar el consentimiento en cualquier momento, sin afectar a la licitud del tratamiento basado en el consentimiento previo.

Estos derechos pueden ejercerse mediante comunicación escrita a la dirección de correo privacidad@smartcare.com, adjuntando una copia de su documento de identidad.

Asimismo, tiene derecho a presentar una reclamación ante la Agencia Española de Protección de Datos (www.aepd.es).

7. RESPONSABILIDAD DEL USUARIO

El usuario declara ser mayor de edad o contar con la autorización de sus padres o tutores legales para utilizar la Aplicación. Asimismo, garantiza que los datos proporcionados son veraces y se compromete a notificar cualquier cambio.

8. MODIFICACIONES DE LA POLÍTICA

SmartCare se reserva el derecho a actualizar esta Política de Privacidad en cualquier momento. Las modificaciones serán notificadas a través de la Aplicación y, en caso de cambios sustanciales, se solicitará nuevamente el consentimiento.

9. ACEPTACIÓN

Al registrarse y utilizar la Aplicación, el usuario acepta los términos de esta Política de Privacidad y otorga su consentimiento para el tratamiento de sus datos de salud en los términos expuestos, necesario para la prestación del servicio de monitoreo y alertas.

Para más información, consulte nuestra página web o contacte con nuestro Delegado de Protección de Datos en la dirección indicada.
''';