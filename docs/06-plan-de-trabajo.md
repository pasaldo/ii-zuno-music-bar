# 06 · Plan de trabajo y validación

## Decisiones confirmadas

- Integración en la barra superior end-4, junto a `Resources`.
- Exclusividad estricta por nombre MPRIS: `org.mpris.MediaPlayer2.zuno`.
- Mostrar título/artista y controles anterior, reproducir/pausar y siguiente.
- Ocultar por completo el widget cuando Zuno no publica un reproductor.
- Proyecto independiente `ii-zuno-music-bar`, siguiendo el patrón de los complementos `ii-*`.
- Pruebas iterativas: primero el componente mínimo, después validación simulada y visual.

## Fases

### Fase 0 — Análisis

- [x] Inspeccionar `BarContent.qml`, `Media.qml` y `MprisController.qml` de end-4.
- [x] Confirmar con `playerctl -l` y D-Bus que Zuno se publica como
  `org.mpris.MediaPlayer2.zuno`.
- [x] Identificar que el widget `Media` incorporado sigue el reproductor activo global; mantenerlo
  intacto y añadir al lado un widget MPRIS independiente filtrado por Zuno.

### Fase 1 — Prototipo mínimo

- [x] Crear `ZunoMedia.qml`, consultando solo el bus MPRIS de Zuno.
- [x] Ocultar el componente si Zuno no está activo.
- [x] Integrar con un parche pequeño y reversible al grupo central de la barra.
- [x] Ejecutar pruebas estáticas/simuladas y probar instalación/reversión sobre copia temporal.
- [ ] Ejecutar `qmllint` cuando esté disponible.
- [ ] Revisar el render en la sesión real y ajustar dimensiones si hace falta.

### Fase 2 — Empaquetado y verificación

- [x] Añadir instalador idempotente, simulación `--dry-run`, verificación y desinstalación segura.
- [x] Probar simulación, instalación, verificación y rollback sobre una copia temporal de end-4.
- [x] Documentar estructura, uso y comando `curl` para GitHub.
- [x] Instalar en la configuración local con backup y verificar el overlay.
- [x] Compactar el widget adicional para evitar que invada el grupo central: controles de 20 px y
  ancho máximo limitado.
- [x] Ocultar los textos de pista del reproductor original y de Zuno; mantener controles y
  progreso/iconos.
- [x] Hacer que el grupo izquierdo calcule el ancho desde su contenido visible y añadir el icono
  `zuno` del tema del sistema junto a sus controles.

### Fase 3 — Publicación

- [x] Revisar README, permisos y estado final.
- [ ] Dejar el proyecto preparado para GitHub bajo `pasaldo/ii-zuno-music-bar`.
- [ ] Actualizar a `Ctrl+Super+R` y comprobar controles con Zuno y ausencia de controles de Firefox.

## Criterios de aceptación

1. Con Zuno activo, el widget adicional muestra sus metadatos y solo sus botones de control.
2. Firefox u otro reproductor activo no cambia el título ni recibe acciones desde este widget.
3. Sin Zuno, el widget queda oculto y no conserva espacio en la barra.
4. El reproductor genérico `Media` que ya venía en end-4 permanece visible y funcional.
5. El parche toca únicamente `modules/ii/bar/BarContent.qml`; archivos nuevos quedan en el overlay.
6. La simulación no modifica nada y la reversión restaura el archivo original guardado.
7. Las pruebas automáticas no dependen de una instancia real de Quickshell ni de Zuno.
