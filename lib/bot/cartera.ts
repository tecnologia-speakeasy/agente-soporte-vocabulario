import { getSqlCartera } from "../db";

/**
 * Lectura del registro de compras: tabla public.cartera_compras de la base "system"
 * (CARTERA_DATABASE_URL). La llenan las pasarelas de pago (webhook de Hotmart) y el equipo de cartera.
 * El bot solo lee, y solo las compras de los productos del Vocabulario de Profesiones.
 */

/** "VOCABULARIO DIC 26" en cartera_productos. Se puede cambiar con CARTERA_PRODUCTO_IDS. */
const PRODUCTOS_POR_DEFECTO = ["95495530-e4c7-4350-9150-569e4be587da"];

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** Estados de cartera_estados que significan que la compra ya no da acceso. */
const ESTADO_NO_VIGENTE = /cancel|reembols|devoluc|sin acceso/i;

/**
 * Productos de cartera que cuentan como compra del vocabulario. CARTERA_PRODUCTO_IDS acepta varios
 * ids separados por comas (por ejemplo, cuando una nueva campaña crea otro producto).
 */
export function productosVocabulario(): string[] {
  const valor = process.env.CARTERA_PRODUCTO_IDS?.trim();
  if (!valor) return PRODUCTOS_POR_DEFECTO;
  const ids = valor
    .split(/[\s,;]+/)
    .map((id) => id.trim().toLowerCase())
    .filter((id) => UUID.test(id));
  return ids.length > 0 ? [...new Set(ids)] : PRODUCTOS_POR_DEFECTO;
}

export interface CompraRegistrada {
  /** Fecha de la compra (AAAA-MM-DD). */
  fecha: string;
  /** Nombre del estado en cartera, o "sin estado" si no tiene uno asignado. */
  estado: string;
  /** false si el estado indica que ya no da acceso (cancelada, reembolsada, sin acceso). */
  vigente: boolean;
  /** Si ya se le activó el acceso a la Plataforma de estudiantes. */
  acceso_plataforma_activo: boolean;
}

export type ConsultaCompras =
  | { estado: "sin_configurar" }
  | { estado: "error"; detalle: string }
  | { estado: "ok"; compras: CompraRegistrada[] };

/**
 * Compras del vocabulario hechas con un correo (ya normalizado: sin espacios y en minúsculas),
 * de la más reciente a la más antigua. Nunca lanza: si la base no está configurada o falla, lo indica.
 */
export async function comprasDelCorreo(correo: string): Promise<ConsultaCompras> {
  const sql = getSqlCartera();
  if (!sql) return { estado: "sin_configurar" };
  try {
    const filas = await sql<{ created_at: Date; estado: string | null; activo_kajabi: boolean }[]>`
      SELECT c.created_at, e.nombre AS estado, c.activo_kajabi
      FROM public.cartera_compras c
      LEFT JOIN public.cartera_estados e ON e.id = c.estado_id
      WHERE c.producto_id = ANY (string_to_array(${productosVocabulario().join(",")}, ',')::uuid[])
        AND lower(regexp_replace(c.correo, '[[:space:]]', '', 'g')) = ${correo}
      ORDER BY c.created_at DESC
      LIMIT 5
    `;
    return {
      estado: "ok",
      compras: filas.map((f) => {
        const estado = f.estado?.trim() || "sin estado";
        return {
          fecha: f.created_at.toISOString().slice(0, 10),
          estado,
          vigente: !ESTADO_NO_VIGENTE.test(estado),
          acceso_plataforma_activo: f.activo_kajabi,
        };
      }),
    };
  } catch (error) {
    const detalle = error instanceof Error ? error.message : String(error);
    console.error(`[cartera] No se pudo consultar el registro de compras: ${detalle}`);
    return { estado: "error", detalle };
  }
}

/** Para /api/health: comprueba la conexión y cuenta las compras de los productos configurados. */
export async function resumenCartera(): Promise<
  | { configurado: false }
  | { configurado: true; ok: true; productos: string[]; compras: number; latencia_ms: number }
  | { configurado: true; ok: false; productos: string[]; error: string }
> {
  const sql = getSqlCartera();
  if (!sql) return { configurado: false };
  const productos = productosVocabulario();
  const inicio = Date.now();
  try {
    const [fila] = await sql<{ compras: number }[]>`
      SELECT count(*)::int AS compras FROM public.cartera_compras
      WHERE producto_id = ANY (string_to_array(${productos.join(",")}, ',')::uuid[])
    `;
    return { configurado: true, ok: true, productos, compras: fila.compras, latencia_ms: Date.now() - inicio };
  } catch (error) {
    return { configurado: true, ok: false, productos, error: error instanceof Error ? error.message : String(error) };
  }
}
