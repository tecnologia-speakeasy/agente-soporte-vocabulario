/**
 * Horario laboral del equipo: lunes a viernes de 8:00 a. m. a 5:30 p. m., hora de Colombia.
 * Fuera de ese horario, quien escribe algo que el bot no atiende recibe un aviso (una vez por periodo).
 * Los festivos se tratan como días hábiles (igual que el flujo de GHL que reemplaza).
 */
export const HORARIO_LABORAL = {
  /** 0 = domingo … 6 = sábado. */
  dias: [1, 2, 3, 4, 5],
  inicio: { hora: 8, minuto: 0 },
  fin: { hora: 17, minuto: 30 },
} as const;

/** Colombia no tiene horario de verano: siempre es UTC-5. */
const DESFASE_COLOMBIA_MS = -5 * 60 * 60 * 1000;

/**
 * Si `ahora` está fuera del horario laboral, devuelve cuándo empezó ese periodo fuera de horario
 * (el cierre del último día hábil a las 5:30 p. m.). Sirve para enviar un solo aviso por periodo.
 * Si está dentro del horario laboral, devuelve null.
 */
export function inicioPeriodoFueraDeHorario(ahora: Date = new Date()): Date | null {
  // Fecha "de reloj" en Colombia, leída con los métodos UTC.
  const local = new Date(ahora.getTime() + DESFASE_COLOMBIA_MS);
  const habil = (dia: number) => (HORARIO_LABORAL.dias as readonly number[]).includes(dia);
  const minutos = local.getUTCHours() * 60 + local.getUTCMinutes();
  const inicio = HORARIO_LABORAL.inicio.hora * 60 + HORARIO_LABORAL.inicio.minuto;
  const fin = HORARIO_LABORAL.fin.hora * 60 + HORARIO_LABORAL.fin.minuto;

  const dia = local.getUTCDay();
  if (habil(dia) && minutos >= inicio && minutos < fin) return null;

  const cierre = new Date(local);
  cierre.setUTCHours(HORARIO_LABORAL.fin.hora, HORARIO_LABORAL.fin.minuto, 0, 0);
  // Antes del cierre de hoy (madrugada o fin de semana): el periodo empezó en el último día hábil.
  if (!(habil(dia) && minutos >= fin)) {
    do cierre.setUTCDate(cierre.getUTCDate() - 1);
    while (!habil(cierre.getUTCDay()));
  }
  return new Date(cierre.getTime() - DESFASE_COLOMBIA_MS);
}
