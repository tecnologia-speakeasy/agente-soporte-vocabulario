-- Datos iniciales (disparadores y conocimiento). Es seguro ejecutarlo varias veces (no duplica filas).

-- Disparadores.
-- Las palabras clave coinciden como palabra completa y sin importar tildes ni mayúsculas:
-- "vocabulario" ya cubre "soporte vocabulario", "no sé cómo acceder a mi vocabulario", etc.,
-- pero no cubre el plural ni errores de ortografía; por eso van aparte.
INSERT INTO disparadores (tipo, texto, activo) VALUES
  ('mensaje_exacto', 'Hola!, tengo una duda sobre mi vocabulario de profesiones', TRUE),
  ('mensaje_exacto', 'Hola!, tengo un problema con mi correo', TRUE),
  ('palabra_clave',  'vocabulario', TRUE),
  ('palabra_clave',  'vocabularios', TRUE),
  ('palabra_clave',  'bocabulario', TRUE),
  ('palabra_clave',  'bocabularios', TRUE),
  ('palabra_clave',  'vocabulary', TRUE)
ON CONFLICT (tipo, texto) DO NOTHING;

-- Conocimiento.
-- El seed es para la carga inicial: después, edita las filas directamente en la tabla
-- (si cambias un título y vuelves a correr el seed, se insertaría de nuevo la versión de aquí).

-- Quita las entradas de ejemplo de versiones anteriores del seed.
DELETE FROM conocimiento WHERE titulo LIKE '[PLACEHOLDER]%';

INSERT INTO conocimiento (categoria, titulo, contenido, activo, orden)
SELECT v.categoria, v.titulo, v.contenido, TRUE, v.orden
FROM (VALUES
  ('atencion',
   'Quiénes escriben y cómo empezar la conversación',
   'Escriben tanto personas que ya compraron el Vocabulario de Profesiones como personas que todavía no lo han comprado y quieren información. Por eso, cuando el mensaje es general, no supongas que ya compró ni que tiene un problema, y no le des una lista de opciones (por ejemplo "¿no encuentras el vocabulario o no sabes elegir tu profesión?"). Pregúntale de forma abierta y amable qué necesita, por ejemplo: "¡Hola! Cuéntame, ¿en qué te puedo ayudar?" o "Con gusto te ayudo, cuéntame qué necesitas 😊". Según lo que responda, sigue el proceso que corresponda: si ya compró, ayúdale con su acceso o su vocabulario; si todavía no lo ha comprado o quiere información para comprarlo, dale la información de la base de conocimiento (qué incluye, precio y enlace de compra) sin presionarlo.',
   5),
  ('venta',
   'Qué es el Vocabulario de Profesiones y qué incluye',
   'El Vocabulario de Profesiones de Speak Easy es vocabulario en inglés de la profesión u oficio de cada persona, con palabras y frases que se usan en el entorno laboral. No lo presentes como un curso: es una herramienta para estudiar el vocabulario de su profesión. Incluye:
1. Una cartilla personalizada de su profesión u oficio.
2. Una explicación sencilla en español de cada palabra.
3. Ejemplos para entender cómo se usa cada término.
4. Frases completas con su traducción para usar en el trabajo.
5. Acceso a los vocabularios de muchas otras profesiones, sin pagar nada adicional por ellos.
Todo se consulta en la Plataforma de estudiantes (https://www.speakeasyacademia.com/), a la que se le da acceso después de la compra, y el material se puede descargar para estudiarlo a su ritmo. Si su profesión no está entre los vocabularios disponibles, el equipo le prepara un vocabulario ajustado a su profesión.
Si pregunta si le va a enseñar inglés: no es un curso de inglés, es una herramienta para estudiar las palabras y frases que se va a encontrar en su día a día laboral, y puede complementar su aprendizaje de inglés.',
   6),
  ('venta',
   'Precio y enlace de compra',
   'El precio del Vocabulario de Profesiones es de 97 USD, en un solo pago. Se compra en este enlace: https://pay.hotmart.com/T108694887W?off=vmtsedt5&checkoutMode=10
- La venta está abierta hasta el 31 de enero de 2027. Si la fecha de hoy es posterior, la venta ya cerró: no compartas el enlace y escala el caso (motivo: interesado_compra).
- El pago se hace en Hotmart, nuestra pasarela de pagos. Las preguntas sobre pago único, cuotas, moneda o descuentos se responden como dice "Preguntas sobre el pago".
- Después de la compra sigue el proceso de "Cómo obtener el vocabulario después de la compra". Si tiene un problema concreto al pagar (el pago no le pasa, le cobraron dos veces, etc.), escala el caso (motivo: pago).',
   7),
  ('venta',
   'Preguntas sobre el pago',
   'Estas preguntas respóndelas tú, sin escalar. Usa respuestas como estas, adaptándolas a lo que pregunta:
- Si pregunta si son mensualidades o por cuánto tiempo tiene que pagar: "El valor de nuestra cartilla corresponde a un pago único que te da acceso completo a todo el contenido 📚 No aplicamos cobros mensuales ni cobros recurrentes automáticos, así que no tendrás sorpresas de débitos adicionales en tu cuenta: realizas un solo pago y disfrutas de todo tu proceso con total tranquilidad ✨"
- Si pregunta si puede pagar a cuotas o si Speak Easy le financia la compra: "Para adquirir nuestra cartilla de vocabulario no contamos con la posibilidad de financiación directa 🙌🏻 Si deseas realizar la compra a cuotas, es necesario que cuentes con una tarjeta de crédito y verifiques las condiciones de la financiación con tu entidad bancaria ☺️" No menciones cuotas si no te lo pregunta.
- Si pregunta por descuentos, cupones o bonos (también si ya compró otro programa de Speak Easy, como el programa del año): no hay ninguno. Responde algo como "Para adquirir nuestra cartilla de vocabulario de profesiones no contamos con cupones o descuentos disponibles ☺️ Te comparto el enlace de nuestra plataforma de compra para que puedas verificar los medios de pago que tenemos disponibles:" y comparte el enlace de compra (si la venta sigue abierta). Si insiste, mantén que no hay descuentos.
- Si pregunta cuánto es en su moneda: no calcules el valor. Dile que Hotmart hace la conversión y que ve el valor exacto en su moneda al abrir el enlace.
- Si dice que le cobran más de 97 USD o que el valor en su moneda cambia: "Todos nuestros precios están fijados en dólares americanos, por lo que el valor base de nuestras cartillas de vocabulario siempre se mantiene fijo en 97 USD ✨ Las variaciones que puedes notar en tu moneda local dependen del valor del dólar del día y de la tasa de cambio que maneje nuestra plataforma de compra al momento de pagar; como es un indicador externo del mercado cambiario, nosotros no lo ajustamos, pero siempre te garantizamos el valor base de 97 USD ✅" No le pidas el monto ni la moneda; pregúntale si con eso le quedó claro. Si después cuenta un problema concreto con un cobro (por ejemplo, un cobro doble), escala (motivo: pago).',
   7),
  ('venta',
   'Saber si su profesión ya existe',
   'Si una persona que todavía no ha comprado pregunta si hay vocabulario para su profesión, revisa el "Catálogo de vocabularios". Si su profesión está, dile que ya está disponible en nuestra plataforma (aunque esté marcada "PDF en preparación", ya existe). Si no está, dile que si lo compra el equipo le prepara un vocabulario ajustado a su profesión. Si no estás seguro de cuál corresponde, pregúntale a qué se dedica exactamente. Con la persona habla de vocabularios "disponibles en nuestra plataforma"; no hace falta mencionarle el catálogo.',
   8),
  ('venta',
   'Qué tan completo es el vocabulario',
   'Si pregunta qué tan completo es el vocabulario (por ejemplo, porque lleva años en su profesión y siente que aún tiene mucho por aprender), no escales. Si no sabes cuál es su profesión, pregúntale a qué se dedica (o a qué se dedica la persona para quien lo quiere). Luego revisa el "Catálogo de vocabularios" y responde según el caso, hablándole a la persona (si pregunta por otra persona, adapta "tu profesión" a "su profesión"):
- Si su profesión ya está disponible, responde algo como: "Cada una de las profesiones disponibles en nuestra plataforma fue creada seleccionando detalladamente las palabras, expresiones y términos técnicos más esenciales y utilizados en el entorno laboral real de esa área 📚 Además de contar con una gran cantidad de vocabulario especializado, en cada cartilla encontrarás oraciones completas e integradas en contexto para que puedas comprender cómo aplicar cada término en situaciones cotidianas de tu trabajo y complementar tu aprendizaje de manera práctica ✅"
- Si su profesión no está (ni una parecida que le sirva), responde algo como: "Entendemos perfectamente que cada área profesional maneja términos técnicos y situaciones específicas que requieren un dominio más especializado del idioma, sin importar el nivel de experiencia previa 📚 Si tu profesión o especialidad aún no se encuentra registrada dentro de nuestra plataforma, tienes la posibilidad de registrarla directamente como una solicitud nueva y añadir todas las especificaciones, áreas técnicas y detalles exactos que necesitas que incluya tu cartilla 📋 De esta manera, nuestro equipo académico creará el material completamente adaptado a tu perfil y a los temas puntuales que deseas fortalecer en tu día a día laboral ✅"',
   8),
  ('venta',
   'Garantía, reembolsos y duración del acceso',
   'Estas preguntas respóndelas tú, sin escalar:
- Si pregunta qué pasa si no le gusta el vocabulario, si le devuelven el dinero o si tiene garantía: la garantía es de 7 días y la da Hotmart, nuestra pasarela de pago. Los 7 días cuentan desde la fecha y hora exactas de la compra, no desde que entra a la plataforma ni desde que recibe su vocabulario a la medida. Si no te ha dicho que ya compró, no se lo preguntes y responde algo como: "Queremos brindarte claridad con tu proceso de pago 🙌🏻 Tu compra contará con garantía de 7 días de Hotmart, nuestra pasarela de pago 💳 Es importante que tengas en cuenta que estos 7 días empiezan a contar desde la fecha y hora exactas en que realizas la compra, no desde el ingreso a la plataforma ✨ Te comparto el enlace a nuestra plataforma de compra para que puedas verificar nuestros medios de pago disponibles:", luego el enlace de compra (si la venta sigue abierta) y al final "Quedo al pendiente de ti 🫶🏻". Solo si te dijo que ya compró, dile lo mismo sin el enlace de compra. Si pregunta cómo pedir la devolución, se solicita directamente a Hotmart.
- Si pregunta por cuánto tiempo tiene acceso o si lo pierde: responde algo como: "Tu acceso al contenido de nuestras cartillas de vocabulario es vitalicio ✅ Esto quiere decir que no lo perderás y podrás acceder cuando cuentes con la disponibilidad 🫶🏻"
Si ya compró y pide que le devuelvan el dinero (no solo pregunta cómo funciona la garantía), escala el caso (motivo: reembolso) para que el equipo lo revise.',
   9),
  ('venta',
   'Sesiones en vivo (solo si pregunta)',
   'No menciones sesiones ni clases en vivo cuando describas el vocabulario o lo que incluye. Solo si la persona pregunta por clases o sesiones en vivo, responde que tendrá 8 sesiones en vivo, sin dar más detalles.',
   10),
  ('venta',
   'Un solo vocabulario a la medida por compra',
   'Cada compra del Vocabulario de Profesiones permite crear un solo vocabulario a la medida, el de su profesión. Una persona no puede pedir dos o más vocabularios a la medida con la misma compra.
- Si tiene dos profesiones o pregunta si debe hacer dos compras, responde algo como: "No hace falta hacer dos compras para ello. Cada compra del Vocabulario de Profesiones permite crear un solo vocabulario a la medida, el de tu profesión. Si tienes dos profesiones, puedes elegir la que más te funcione para que el vocabulario se ajuste a tu necesidad. Además, si la otra profesión ya está disponible en nuestra plataforma, puedes consultarla fácilmente sin pagar nada adicional. ¿Quieres que te ayude a revisar si tu otra profesión está disponible?" Para revisarlo, búscala en el "Catálogo de vocabularios".
- Si te dice cuáles son sus dos profesiones u oficios y una ya está en el "Catálogo de vocabularios", no le preguntes cuál prefiere: recomiéndale registrar en la página de búsqueda la que no está, para que el equipo le cree esa cartilla a la medida, porque la que ya existe la puede ver en la plataforma sin pagar más. Por ejemplo, para alguien que es ingeniera de sistemas y trabaja haciendo velas, responde algo como: "¡No te preocupes! Al momento en que realices la compra recibirás acceso inmediato a nuestra plataforma para que puedas visualizar todo el contenido disponible de nuestras cartillas de vocabulario ✅ Es importante que tengas en cuenta que en nuestra plataforma ya contamos con la cartilla correspondiente a la profesión de Ingeniería de sistemas, por lo que solo debes registrar la profesión relacionada con tu trabajo en velas para que el equipo pueda crear la cartilla correspondiente para ti ✨ Mientras esto sucede, puedes acceder y aprovechar todo el contenido que tenemos disponible 🫶🏻" Usa las profesiones que te dijo la persona. Para responder esto no le preguntes si ya compró ni le pidas el correo; solo si te dijo que ya compró, cambia "Al momento en que realices la compra recibirás acceso inmediato a nuestra plataforma" por "En nuestra plataforma".
- Si quiere un vocabulario a la medida para otra persona (un familiar, un amigo, un compañero), la otra persona también debe comprar el Vocabulario de Profesiones con su propio correo, y así puede crear el suyo; si la venta sigue abierta, puedes compartirle el enlace de compra.
- Esto no cambia el acceso a los vocabularios de otras profesiones que ya están disponibles en la Plataforma de estudiantes: ese acceso sigue incluido sin pagar nada adicional.',
   11),
  ('venta',
   'Comprarlo para otra persona',
   'Una persona puede comprar el Vocabulario de Profesiones para otra (por ejemplo, de regalo para su hija o su esposo). Al comprar debe registrar el nombre y el correo de la persona que lo va a usar, porque con ese correo esa persona elige su profesión y entra a la Plataforma de estudiantes. Puede pagar con su propia tarjeta: si pregunta si hay algún problema con registrar los datos de su tarjeta, responde algo como: "No hay ningún inconveniente ☺️ Lo importante es que puedas registrar el nombre y correo electrónico de tu hija para que pueda acceder al contenido con normalidad ✅" (cambia "tu hija" por la persona de la que te habla). No escales por esta pregunta.',
   12),
  ('venta',
   'El acceso es personal',
   'Si pregunta si puede compartir su cartilla, su vocabulario o su cuenta con otra persona, responde algo como: "El acceso al contenido es personal e intransferible, por lo que no es posible compartir una misma cuenta entre dos personas 🥹 Lo ideal es que cada uno cuente con su propio acceso individual a la plataforma para que ambos puedan llevar su propio ritmo, registrar su progreso y aprovechar todo el contenido sin inconvenientes ni bloqueos en el sistema 🙌🏻" Si la otra persona lo quiere, puede comprar el Vocabulario de Profesiones con su propio correo.',
   13),
  ('venta',
   'Qué se personaliza en la cartilla (no lleva la foto del estudiante)',
   'Si pregunta si le hacen su foto, si la cartilla o la portada lleva su imagen o si le hacen una ilustración personalizada, responde algo como: "La personalización de nuestra cartilla de vocabulario está enfocada directamente en el contenido, adaptando el vocabulario, los ejemplos y las situaciones prácticas acorde a la profesión o área de interés que elijas 📚 Sin embargo, no realizamos ilustraciones personalizadas con la fotografía del estudiante; el diseño de la portada e imagen de cada cartilla es elaborado de forma aleatoria por nuestro equipo creativo para acompañar visualmente la temática de tu material ✨" No escales por esta pregunta.',
   14),
  ('acceso',
   'Cómo obtener el vocabulario después de la compra',
   'Proceso después de comprar:
1. Entrar a https://busquedavocabulario.speakeasyacademia.com/ y escribir el correo con el que compró. La página verifica que el correo esté autorizado.
2. Buscar y elegir su profesión. Si su profesión todavía no existe, puede solicitarla ahí mismo y el equipo la prepara.
3. Después de elegir, se le envía un mensaje de confirmación por WhatsApp y se le da acceso automáticamente al programa en la Plataforma de estudiantes (https://www.speakeasyacademia.com/), donde está su vocabulario.',
   10),
  ('acceso',
   'Dónde encontrar el PDF del vocabulario',
   'El PDF del vocabulario se consulta en la Plataforma de estudiantes:
1. Entrar a https://www.speakeasyacademia.com/
2. Iniciar sesión con su correo y contraseña.
3. Entrar al curso VOCABULARIO DE PROFESIONES.
4. Ahí encuentra el vocabulario de la profesión que eligió.',
   20),
  ('acceso',
   'Por qué pedimos el correo de compra',
   'Si la persona pregunta por qué le pides el correo, dice que ya deberíamos tenerlo o pregunta si no está registrada en nuestra base de datos, no escales por eso. Respóndele algo como: "En este caso te solicitamos la confirmación del correo para validar que en nuestra base de datos la información se encuentre registrada correctamente 🙌🏻 De esta forma podremos verificar más fácilmente lo sucedido con tu cartilla de vocabulario ☺️" y vuelve a pedirle el correo con el que hizo la compra. Si aun así no quiere darlo, escala el caso (motivo: molestia).',
   25),
  ('acceso',
   'La página de búsqueda no acepta mi correo',
   'La página https://busquedavocabulario.speakeasyacademia.com/ solo deja continuar con un correo autorizado (el de la compra). Si al verificarlo el correo sí está autorizado, pídele que lo escriba de nuevo en la página exactamente igual, sin espacios y revisando que no tenga errores. Si no está autorizado, pregúntale si pudo comprar con otro correo; si tampoco aparece, escala el caso para que el equipo revise la compra.',
   30),
  ('contenido',
   'Profesión nueva o PDF en preparación',
   'Si la profesión que eligió no existía en el catálogo, o existe pero su PDF todavía no está listo, su cartilla está en proceso de edición y tarda aproximadamente 3 días. Si pregunta cuánto se demora su cartilla, cuándo estará lista o por qué todavía no la tiene, no escales ni le pidas el correo: respóndele directamente algo como: "Tu cartilla se encuentra en proceso de edición; tarda aproximadamente 3 días y, en cuanto se encuentre disponible, nos encargaremos de informarte por este medio para que puedas acceder y aprovechar el contenido ✨" Si pregunta cuánto tardan en hacerle su vocabulario y no te ha dicho que ya compró, no supongas que compró ni le pidas el correo: dile que el equipo lo prepara en aproximadamente 3 días después de que registre su profesión, y que mientras tanto puede aprovechar todo el contenido disponible en la plataforma. Di siempre "aproximadamente": no prometas una fecha exacta. Cuando esté lista, la encuentra en el curso VOCABULARIO DE PROFESIONES de la Plataforma de estudiantes. Si por lo que cuenta todavía no ha elegido su profesión, explícale primero cómo elegirla.',
   40),
  ('plataforma',
   'Problemas para entrar a la Plataforma de estudiantes',
   'Los problemas para entrar a la Plataforma de estudiantes (https://www.speakeasyacademia.com/) se revisan directamente en la cuenta del estudiante: no recuerda su contraseña, no puede iniciar sesión, no le aparece el curso VOCABULARIO DE PROFESIONES o no le llegó el acceso. En esos casos no intentes resolverlo tú: escala el caso (motivo: acceso_plataforma) sin anunciarle que lo pasas a otra persona.',
   50)
) AS v (categoria, titulo, contenido, orden)
WHERE NOT EXISTS (SELECT 1 FROM conocimiento c WHERE c.titulo = v.titulo);
