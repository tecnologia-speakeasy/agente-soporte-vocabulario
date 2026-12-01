"use server";

import { refresh } from "next/cache";
import { redirect } from "next/navigation";
import { guardarRevisionSesion } from "@/lib/admin/datos";
import { contrasenaCorrecta, contrasenaPanel, destinoSeguro, problemaContrasena } from "@/lib/admin/firma";
import {
  abrirSesionPanel,
  cerrarSesionPanel,
  exigirSesionPanel,
  guardarIncluirPruebas,
} from "@/lib/admin/sesion";

export interface EstadoLogin {
  error: string | null;
}

export async function iniciarSesion(_previo: EstadoLogin, formData: FormData): Promise<EstadoLogin> {
  const contrasena = contrasenaPanel();
  if (!contrasena) return { error: problemaContrasena() ?? "La contraseña del panel no está configurada." };

  const escrita = String(formData.get("contrasena") ?? "");
  if (!escrita || !contrasenaCorrecta(escrita, contrasena)) {
    // Una pequeña espera hace más lento probar contraseñas por fuerza bruta.
    await new Promise((resolve) => setTimeout(resolve, 800));
    return { error: "La contraseña no es correcta." };
  }

  await abrirSesionPanel(contrasena);
  redirect(destinoSeguro(formData.get("siguiente")));
}

export async function cerrarSesion(): Promise<void> {
  await cerrarSesionPanel();
  redirect("/admin/login");
}

export interface EstadoRevision {
  tipo: "ok" | "error" | null;
  mensaje: string;
  /** La nota tal como quedó en la base (solo cuando tipo = "ok"). */
  nota: string | null;
  /** Momento del guardado (ms), para mostrar la hora y distinguir dos guardados seguidos. */
  guardadoEn: number | null;
}

/** Deja la nota como se guarda: sin espacios sobrantes, con saltos de línea "\n" y vacía = null. */
function normalizarNota(texto: string): string | null {
  return texto.replace(/\r\n?/g, "\n").trim().slice(0, 2000) || null;
}

/**
 * Guarda la revisión de una conversación: la nota y, según el botón, la marca
 * ("bien", "mal", "quitar" o "conservar" para guardar solo la nota).
 * Confirma leyendo lo que quedó en la base.
 */
export async function guardarRevision(
  sesionId: number,
  _previo: EstadoRevision,
  formData: FormData,
): Promise<EstadoRevision> {
  await exigirSesionPanel();
  const fallo = (mensaje: string): EstadoRevision => ({ tipo: "error", mensaje, nota: null, guardadoEn: null });
  if (!Number.isInteger(sesionId) || sesionId <= 0) return fallo("La conversación no es válida.");

  const valor = formData.get("revision");
  const revision = valor === "bien" || valor === "mal" ? valor : valor === "quitar" ? null : "conservar";
  const nota = normalizarNota(String(formData.get("nota") ?? ""));

  let guardado: Awaited<ReturnType<typeof guardarRevisionSesion>>;
  try {
    guardado = await guardarRevisionSesion(sesionId, revision, nota);
  } catch (error) {
    console.error("[admin] No se pudo guardar la revisión:", error);
    return fallo("No se pudo guardar. Revisa la conexión e inténtalo de nuevo.");
  }
  if (!guardado) return fallo("No se encontró la conversación; no se guardó nada.");
  if (guardado.nota !== nota) return fallo("La nota no quedó guardada como se escribió. Inténtalo de nuevo.");

  refresh();
  const conNota = guardado.nota ? " y la nota" : "";
  const mensaje =
    revision === "conservar"
      ? guardado.nota
        ? "Nota guardada"
        : "Nota borrada"
      : revision === null
        ? `Revisión quitada${guardado.nota ? " (la nota se conserva)" : ""}`
        : `Guardado: respondió ${revision}${conNota}`;
  return { tipo: "ok", mensaje, nota: guardado.nota, guardadoEn: Date.now() };
}

/** Muestra u oculta las conversaciones de prueba en todo el panel (la página se vuelve a mostrar sola). */
export async function cambiarIncluirPruebas(incluir: boolean): Promise<void> {
  await exigirSesionPanel();
  await guardarIncluirPruebas(incluir === true);
}
