"use client";

import { useActionState, useState } from "react";
import type { EstadoRevision } from "@/app/admin/acciones";

const inicial: EstadoRevision = { tipo: null, mensaje: "", nota: null, guardadoEn: null };

/** Igual que en el servidor: así se compara el texto escrito con lo que quedó guardado. */
function comoSeGuarda(texto: string): string {
  return texto.replace(/\r\n?/g, "\n").trim().slice(0, 2000);
}

function horaLocal(ms: number): string {
  return new Date(ms).toLocaleTimeString("es-CO", { hour: "numeric", minute: "2-digit" });
}

export function FormularioRevision({
  accion,
  revision,
  nota,
}: {
  accion: (previo: EstadoRevision, formData: FormData) => Promise<EstadoRevision>;
  revision: "bien" | "mal" | null;
  nota: string | null;
}) {
  const [estado, enviar, pendiente] = useActionState(accion, inicial);
  const [texto, setTexto] = useState(nota ?? "");

  const guardada = (estado.tipo === "ok" ? estado.nota : nota) ?? "";
  const sinGuardar = comoSeGuarda(texto) !== guardada;
  const boton = "flex-1 rounded-lg border px-3 py-2 text-sm font-semibold transition-colors disabled:opacity-60";

  let aviso: { texto: string; clase: string } | null = null;
  if (pendiente) aviso = { texto: "Guardando…", clase: "text-tinta-3" };
  else if (estado.tipo === "error") aviso = { texto: estado.mensaje, clase: "font-semibold text-critico" };
  else if (sinGuardar) aviso = { texto: "Cambios sin guardar", clase: "text-aviso" };
  else if (estado.tipo === "ok" && estado.guardadoEn)
    aviso = { texto: `✓ ${estado.mensaje} · ${horaLocal(estado.guardadoEn)}`, clase: "text-exito" };
  else if (guardada) aviso = { texto: "✓ Nota guardada", clase: "text-exito" };

  return (
    <form action={enviar} className="flex flex-col gap-3">
      <div className="flex flex-col gap-1">
        <label htmlFor="nota" className="text-xs font-semibold text-tinta-2">
          Nota (opcional)
        </label>
        <textarea
          id="nota"
          name="nota"
          rows={3}
          maxLength={2000}
          value={texto}
          onChange={(e) => setTexto(e.target.value)}
          placeholder="Qué estuvo bien o qué debió responder distinto"
          aria-describedby="estado-nota"
          className="rounded-lg border border-borde bg-superficie px-3 py-2 text-sm"
        />
        <div className="flex items-center justify-between gap-2">
          <p id="estado-nota" role="status" className={`min-w-0 text-xs ${aviso?.clase ?? ""}`}>
            {aviso?.texto}
          </p>
          <button
            type="submit"
            name="revision"
            value="conservar"
            disabled={pendiente}
            className="shrink-0 rounded-lg bg-morado px-3 py-1.5 text-sm font-semibold text-white transition-colors hover:bg-morado-hover disabled:opacity-60"
          >
            Guardar nota
          </button>
        </div>
      </div>
      <div className="flex gap-2">
        <button
          type="submit"
          name="revision"
          value="bien"
          disabled={pendiente}
          className={`${boton} ${revision === "bien" ? "border-exito bg-exito-fondo text-exito" : "border-borde hover:bg-superficie-2"}`}
        >
          ✓ Respondió bien
        </button>
        <button
          type="submit"
          name="revision"
          value="mal"
          disabled={pendiente}
          className={`${boton} ${revision === "mal" ? "border-critico bg-critico-fondo text-critico" : "border-borde hover:bg-superficie-2"}`}
        >
          ✕ Respondió mal
        </button>
      </div>
      {revision && (
        <button
          type="submit"
          name="revision"
          value="quitar"
          disabled={pendiente}
          className="text-xs text-tinta-3 hover:text-tinta hover:underline disabled:opacity-60"
        >
          Quitar revisión
        </button>
      )}
    </form>
  );
}
