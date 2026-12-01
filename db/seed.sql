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
   'El precio del Vocabulario de Profesiones es de 97 USD. Si pregunta por descuentos, no hay ninguno. Se compra en este enlace: https://pay.hotmart.com/T108694887W?off=vmtsedt5&checkoutMode=10
- La venta está abierta hasta el 4 de enero de 2027. Si la fecha de hoy es posterior, la venta ya cerró: no compartas el enlace y escala el caso (motivo: interesado_compra).
- El pago se hace en Hotmart, nuestra pasarela de pagos. Si pregunta cuánto es en su moneda, no calcules el valor: dile que Hotmart hace la conversión automáticamente y que ve el valor exacto en su moneda al abrir el enlace.
- No menciones cuotas ni formas de pago por tu cuenta. Si pregunta si puede pagar a cuotas o cómo puede pagar, responde solo que las opciones de pago las ve al abrir el enlace y que las maneja directamente Hotmart, nuestra pasarela de pagos. No digas si Speak Easy acepta o no pagos a cuotas.
- Después de la compra sigue el proceso de "Cómo obtener el vocabulario después de la compra". Si tiene problemas para pagar, escala el caso (motivo: pago).',
   7),
  ('venta',
   'Saber si su profesión ya existe',
   'Si una persona que todavía no ha comprado pregunta si hay vocabulario para su profesión, revisa el "Catálogo de vocabularios". Si su profesión está, díselo (aunque esté marcada "PDF en preparación", ya existe). Si no está, dile que si lo compra el equipo le prepara un vocabulario ajustado a su profesión. Si no estás seguro de cuál corresponde, pregúntale a qué se dedica exactamente.',
   8),
  ('venta',
   'Garantía, reembolsos y duración del acceso',
   'Las preguntas sobre garantía, reembolsos o por cuánto tiempo tiene acceso al vocabulario las responde directamente el equipo de soporte. No des información sobre eso ni la deduzcas: escala el caso (motivo: reembolso si pregunta por garantía o reembolsos; motivo: duracion_acceso si pregunta cuánto dura el acceso).',
   9),
  ('venta',
   'Sesiones en vivo (solo si pregunta)',
   'No menciones sesiones ni clases en vivo cuando describas el vocabulario o lo que incluye. Solo si la persona pregunta por clases o sesiones en vivo, responde que tendrá 8 sesiones en vivo, sin dar más detalles.',
   10),
  ('venta',
   'Un solo vocabulario a la medida por compra',
   'Cada compra del Vocabulario de Profesiones permite mandar a hacer un solo vocabulario a la medida (el de su profesión). Una persona no puede mandar a hacer dos o más vocabularios a la medida con la misma compra. Si tiene dos profesiones, dile que con su compra puede pedir uno solo y que elija el que más le sirva; si la otra profesión ya está en el "Catálogo de vocabularios", también la puede consultar en la plataforma sin pagar más. Si quiere uno para otra persona (un familiar, un amigo, un compañero), la otra persona también debe comprar el Vocabulario de Profesiones con su propio correo, y así puede mandar a hacer el suyo; si la venta sigue abierta, puedes compartirle el enlace de compra. Esto no cambia el acceso a los vocabularios de otras profesiones que ya existen en la Plataforma de estudiantes: ese acceso sigue incluido sin pagar nada adicional.',
   11),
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
   'La página de búsqueda no acepta mi correo',
   'La página https://busquedavocabulario.speakeasyacademia.com/ solo deja continuar con un correo autorizado (el de la compra). Si al verificarlo el correo sí está autorizado, pídele que lo escriba de nuevo en la página exactamente igual, sin espacios y revisando que no tenga errores. Si no está autorizado, pregúntale si pudo comprar con otro correo; si tampoco aparece, escala el caso para que el equipo revise la compra.',
   30),
  ('contenido',
   'Profesión nueva o PDF en preparación',
   'Si la profesión que eligió no existía en el catálogo, o existe pero su PDF todavía no está listo, el equipo de Speak Easy lo está preparando. Cuando esté listo se le avisará por WhatsApp y lo encontrará en el curso VOCABULARIO DE PROFESIONES de la Plataforma de estudiantes. No hay una fecha exacta: dile que pronto estará listo.',
   40),
  ('plataforma',
   'Problemas para entrar a la Plataforma de estudiantes',
   'Los problemas para entrar a la Plataforma de estudiantes (https://www.speakeasyacademia.com/) se revisan directamente en la cuenta del estudiante: no recuerda su contraseña, no puede iniciar sesión, no le aparece el curso VOCABULARIO DE PROFESIONES o no le llegó el acceso. En esos casos no intentes resolverlo tú: escala el caso (motivo: acceso_plataforma) sin anunciarle que lo pasas a otra persona.',
   50)
) AS v (categoria, titulo, contenido, orden)
WHERE NOT EXISTS (SELECT 1 FROM conocimiento c WHERE c.titulo = v.titulo);
