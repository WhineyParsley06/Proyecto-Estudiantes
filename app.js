"use strict";
(() => {
  const elements = Object.fromEntries(["course", "rows", "status", "error", "empty", "count", "reload"].map(id => [id, document.getElementById(id)]));
  let enrollments = [];
  let loading = false;
  const dateFormatter = new Intl.DateTimeFormat("es-CO", {timeZone: "UTC", day: "2-digit", month: "short", year: "numeric"});
  const collator = new Intl.Collator("es");
  function cell(text, className) {
    const td = document.createElement("td");
    td.textContent = text;
    if (className) td.className = className;
    return td;
  }
  function metrics(rows) {
    document.getElementById("metric-enrollments").textContent = rows.length;
    document.getElementById("metric-students").textContent = new Set(rows.map(row => row.id_estudiante)).size;
    document.getElementById("metric-never").textContent = rows.filter(row => row.nunca_ingreso).length;
  }
  function render() {
    const selected = elements.course.value;
    const visible = enrollments.filter(row => !selected || String(row.id_curso) === selected);
    metrics(visible);
    elements.count.textContent = visible.length + (visible.length === 1 ? " matrícula encontrada" : " matrículas encontradas");
    const fragment = document.createDocumentFragment();
    for (const row of visible) {
      const tr = document.createElement("tr");
      tr.append(cell(row.nombre), cell(row.correo));
      const courseCell = cell(row.curso);
      const code = document.createElement("small");
      code.textContent = row.codigo;
      courseCell.append(code);
      tr.append(courseCell);
      if (row.nunca_ingreso) {
        const access = cell("");
        const badge = document.createElement("span");
        badge.className = "badge";
        badge.textContent = "Nunca ingresó";
        access.append(badge);
        tr.append(access, cell("—", "numeric"));
      } else {
        tr.append(cell(dateFormatter.format(new Date(row.ultimo_acceso + "T00:00:00Z"))), cell(String(row.dias_sin_ingresar), "numeric days"));
      }
      fragment.append(tr);
    }
    elements.rows.replaceChildren(fragment);
    elements.empty.hidden = visible.length !== 0;
  }
  async function read(endpoint) {
    const config = window.SUPABASE_CONFIG;
    if (!config?.url || !config?.publishableKey) throw new Error("Falta la configuración de Supabase.");
    const response = await fetch(config.url + "/rest/v1/" + endpoint, {
      headers: {apikey: config.publishableKey, Accept: "application/json"},
      signal: AbortSignal.timeout(20000),
      cache: "no-store"
    });
    if (!response.ok) throw new Error("La consulta respondió con estado " + response.status);
    return response.json();
  }
  async function load() {
    if (loading) return;
    loading = true;
    elements.reload.disabled = true;
    elements.course.disabled = true;
    elements.error.hidden = true;
    elements.empty.hidden = true;
    elements.status.hidden = false;
    elements.count.textContent = "Consultando datos…";
    elements.rows.replaceChildren();
    for (const id of ["metric-enrollments", "metric-students", "metric-never"]) document.getElementById(id).textContent = "—";
    const selected = elements.course.value;
    try {
      const [rows, courses] = await Promise.all([
        read("estudiantes_inactivos?select=id_matricula,id_estudiante,nombre,correo,id_curso,codigo,curso,ultimo_acceso,dias_sin_ingresar,nunca_ingreso&order=id_curso.asc,id_matricula.asc&limit=1000"),
        read("cursos?select=id_curso,codigo,nombre&order=id_curso.asc&limit=1000")
      ]);
      if (!Array.isArray(rows) || !Array.isArray(courses)) throw new Error("Respuesta inesperada.");
      enrollments = rows.sort((a,b) => a.id_curso - b.id_curso || collator.compare(a.nombre,b.nombre) || a.id_matricula - b.id_matricula);
      elements.course.replaceChildren(new Option("Todos los cursos", ""));
      for (const course of courses) elements.course.add(new Option(course.codigo + " · " + course.nombre, String(course.id_curso)));
      if (courses.some(course => String(course.id_curso) === selected)) elements.course.value = selected;
      elements.course.disabled = false;
      render();
    } catch (error) {
      elements.error.hidden = false;
      elements.count.textContent = "Información no disponible";
      console.error("Error al consultar Supabase:", error.message);
    } finally {
      elements.status.hidden = true;
      elements.reload.disabled = false;
      loading = false;
    }
  }
  elements.course.addEventListener("change", render);
  elements.reload.addEventListener("click", load);
  load();
})();
