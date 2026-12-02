-- Avisos de "fuera de horario" que envía el bot a quien escribe algo que no atiende.
-- Uno por contacto y periodo fuera de horario: la restricción UNIQUE evita repetirlo aunque lleguen
-- varios mensajes al mismo tiempo.
CREATE TABLE IF NOT EXISTS avisos_fuera_de_horario (
  id              BIGSERIAL PRIMARY KEY,
  contact_id      TEXT NOT NULL,
  -- Inicio del periodo fuera de horario (cierre del último día hábil).
  periodo         TIMESTAMPTZ NOT NULL,
  -- sin_disparador: el mensaje no activó al bot; etiqueta: el contacto tiene humano/requiere_humano.
  motivo          TEXT NOT NULL CHECK (motivo IN ('sin_disparador', 'etiqueta')),
  ghl_message_id  TEXT,
  es_prueba       BOOLEAN NOT NULL DEFAULT FALSE,
  enviado_en      TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (contact_id, periodo)
);
CREATE INDEX IF NOT EXISTS avisos_fuera_de_horario_enviado_idx ON avisos_fuera_de_horario (enviado_en DESC);
