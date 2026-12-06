# HELLS HUB

Plataforma web responsive de centro digital. Incluye dashboard, categorías, sección Studio integrada, reproductor musical, comunidad, perfil, configuración, Premium preparado y base de autenticación Supabase opcional.

## 1. Probar en tu PC

1. Extrae `HELLS-HUB.zip`.
2. Abre la carpeta `hells-hub` en VS Code.
3. Inicia un servidor local (por ejemplo, Live Server). No abras directamente `index.html` si quieres cargar `playlist.json` correctamente.
4. Abre la dirección local que te indique Live Server.

## 2. Publicar en GitHub Pages

1. Crea un repositorio en GitHub.
2. Sube el contenido de esta carpeta, manteniendo todas las subcarpetas.
3. Ve a **Settings → Pages**.
4. Selecciona **Deploy from a branch**, rama `main` y carpeta `/ (root)`.
5. Guarda y espera la publicación.

GitHub Pages aloja archivos estáticos; no proporciona base de datos ni autenticación por sí mismo. Para cuentas reales sigue el paso de Supabase.

## 3. Activar autenticación real con Supabase

1. Crea un proyecto en Supabase.
2. Abre **SQL Editor** y ejecuta el contenido de `backend/schema.sql`.
3. En **Project Settings → API** copia Project URL y la clave publicable/anon.
4. Pega esos dos valores en `config.js` en `supabaseUrl` y `supabaseAnonKey`.
5. En **Authentication → URL Configuration**, configura la URL de tu web publicada como Site URL y Redirect URL.
6. Habilita confirmación de correo si deseas exigirla.
7. Registra tu cuenta. Para hacerla administradora, localiza su UUID en Authentication → Users y ejecuta el `UPDATE` comentado al final de `backend/schema.sql` sustituyendo el UUID.

La clave `anon`/publishable está diseñada para uso público con RLS. **Nunca** publiques `service_role`, contraseñas de servidor ni secretos. Las políticas SQL son obligatorias; ocultar un botón en el navegador no es seguridad.

El rol de administrador debe asignarse únicamente desde un entorno de confianza. No se permite que un usuario cambie su propio rol o membresía desde el formulario de perfil.

## 4. Agregar música

Edita `playlist.json` y agrega una entrada por canción:

```json
{
  "title": "Nombre de canción",
  "artist": "Artista",
  "cover": "assets/cover.svg",
  "src": "https://TU-URL-REAL/archivo.mp3"
}
```

Usa URLs reales de archivos de audio que controles o tengas permiso para alojar. El reproductor no incluye enlaces inventados. La reproducción depende del formato, CORS y disponibilidad del servidor de audio.

## 5. HELLS STUDIO / 3105

La sección Studio carga el proyecto suministrado desde `studio/3105-Studio/`. Conserva las operaciones de crear, abrir, editar y extraer que existen en esa reconstrucción. El procesamiento de archivos es local en el navegador.

**Límite de compatibilidad:** el README del proyecto de origen declara que usa un contenedor JSON propio `3105-studio`. No se ha probado ni demostrado compatibilidad con archivos binarios/cifrados de la aplicación original 3105. Haz copias de seguridad y prueba con archivos no importantes.

## 6. Estadísticas

Por defecto, `config.js` marca `demoStats: true`; las cifras del dashboard están identificadas como demostración. Cuando Supabase esté configurado y las tablas tengan datos, puedes cambiar `demoStats` a `false` para consultar recuentos reales de perfiles y descargas. El gráfico de actividad sigue siendo ilustrativo hasta conectar una tabla/servicio de eventos y una política de lectura adecuada.

## 7. Comunidad y Premium

Añade `communityUrl` en `config.js` para enlazar tu comunidad. No se incluyen pagos ficticios. El estado Premium se muestra desde `profiles.membership_status` y requiere que un proceso administrativo/servidor de confianza actualice la membresía tras verificarla. No implementes esa actualización desde el cliente público.

## 8. Notas

- HTML, CSS y JavaScript sin proceso de compilación.
- Responsive para escritorio, tablet y móvil.
- La conexión de Google Fonts es opcional; se usan fuentes de sistema como fallback.
- Supabase JS se carga desde CDN cuando hay conexión.
- El área administrativa es visible solo tras consultar el rol del perfil; la protección real debe mantenerse en RLS/backend.
- El reproductor necesita enlaces HTTPS accesibles desde el navegador.
