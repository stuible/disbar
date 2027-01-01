<p align="right"><a href="../README.md" title="English">EN</a> · ES · <a href="README.de.md" title="Deutsch">DE</a> · <a href="README.pl.md" title="Polski">PL</a> · <a href="README.pt-BR.md" title="Português (Brasil)">PT-BR</a> · <a href="README.zh-Hans.md" title="简体中文">简体</a> · <a href="README.zh-Hant.md" title="繁體中文">繁體</a> · <a href="README.ja.md" title="日本語">日本語</a> · <a href="README.ru.md" title="Русский">РУС</a></p>

<h1 align="center">
  <img src="../Assets/readme-header.svg" alt="Disbar" width="188" height="64">
</h1>

<p align="center">
  Oculta la molesta actividad en directo y el icono de la barra de menús que aparecen con la <strong>Anulación de las protecciones del sistema y las apps</strong>. ¡Planta cara al Estado niñera de Apple!
</p>

<p align="center">
  <strong><a href="https://github.com/stuible/disbar/releases/latest">Descargar Disbar</a></strong>
  &nbsp;·&nbsp; <a href="#instalar-con-homebrew">Instalar con Homebrew</a>
  &nbsp;·&nbsp; macOS 27.3 y 27.4
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../Assets/screenshots/main-dark.es.png">
    <img src="../Assets/screenshots/main-light.es.png" alt="La ventana de Disbar: Disbar está activado y el indicador de anulación de protecciones está en Ninguno, así que no aparecen ni la actividad en directo ni el icono de la barra de menús." width="500">
  </picture>
</p>

## Funciones

- **Elige qué muestra macOS** cuando una app usa la anulación de protecciones: nada, un pequeño icono en la barra de menús o la actividad en directo (la píldora de la Dynamic Island en los MacBook Pro compatibles).
- **Apps de confianza:** muestra ese indicador solo para las apps en las que no confías, para que las que usas a diario no te molesten. También puedes confiar automáticamente en las apps nuevas.
- **Lo mantiene así:** quita el icono de la barra de menús cuando macOS lo vuelve a mostrar tras reiniciar, reactivar o desbloquear el Mac, normalmente antes de que llegues a verlo. También funciona sin el permiso de anulación de protecciones ([#25](https://github.com/stuible/disbar/issues/25)).

## Descarga e instalación

**[Descarga la última versión (`Disbar.dmg`)](https://github.com/stuible/disbar/releases/latest)** (macOS 27.3 o posterior, Apple Silicon).

1. **Instala la app:** abre el DMG y arrastra **Disbar** a **Aplicaciones**.
2. **Abre Disbar** y haz clic en **Continuar** en la pantalla de bienvenida.
3. **Permite el acceso:** haz clic en **Permitir…** junto a cada archivo de ajustes y luego en **Permitir** en la ventana que se abre. Si macOS te pregunta por los datos de otras apps, haz clic en **Permitir**. No hace falta el acceso total al disco.
   - **Anulación de las protecciones del sistema y las apps (recomendado):** permite a Disbar confirmar que el icono de la barra de menús ha desaparecido y volver a quitarlo enseguida si reaparece. Sin este permiso, Disbar sigue ocultando el icono gracias al registro de macOS, pero no puede confirmarlo en pantalla. Haz clic en **Abrir Ajustes…**, añade Disbar con **+**, haz clic en **Anular protecciones del sistema**, luego en **Aceptar** junto a cada elemento y en **Permitir anular las protecciones del sistema y las apps**.
4. Haz clic en **Continuar** y **elige qué ver:** **Ninguno**, **Icono en la barra de menús** o **Actividad en directo**. Si eliges el icono o la actividad en directo, usa **Mostrarlo en** para seleccionar **Todas las apps** o solo las **Apps que no son de confianza**. Después, haz clic en **Listo**.

Disbar solo cambia dos ajustes del propio macOS: la lista de la barra de menús del Centro de control (`~/Library/Group Containers/group.com.apple.controlcenter/Library/Preferences`) y la lista de apps con la actividad en directo oculta (`~/Library/Preferences/com.apple.universalaccess.plist`). Nada sale de tu Mac.

### Cómo usar Disbar

- **Indicador de anulación de protecciones:** lo que muestra macOS mientras una app usa la anulación de protecciones.
  - **Ninguno:** nada. Disbar oculta tanto la actividad en directo como el icono de la barra de menús que macOS muestra en su lugar.
  - **Icono en la barra de menús:** las actividades en directo siguen ocultas y solo aparece el pequeño icono de la barra de menús.
  - **Actividad en directo:** la actividad en directo, tal como la muestra macOS.
- **Mostrarlo en:** **Todas las apps** o solo las **Apps que no son de confianza**. Con la segunda opción, la lista **Apps de confianza** muestra todas las apps que usan la anulación de protecciones, empezando por las más recientes. Activa una app para confiar en ella: las apps de confianza nunca muestran un indicador. **Confiar automáticamente en las apps nuevas** decide si también se confía en las apps que Disbar aún no ha detectado. **+** añade una app y la marca como de confianza. Con **Actividad en directo**, **−** quita una app de la lista.

### Solución de problemas

- **Consulta el mensaje de estado** en la parte superior de la ventana de Disbar. Indica qué ha podido confirmar Disbar o qué necesita tu atención. Si puedes hacer algo desde ahí, aparece un botón debajo del mensaje.
- **Falta el acceso o se ha retirado:** elige **Disbar › Permisos…** para volver al paso de acceso y haz clic otra vez en **Permitir…**.
- **El icono ha vuelto tras reiniciar o el estado dice que Disbar “no puede confirmar” si está oculto:** comprueba que Disbar tenga permitida la Anulación de las protecciones del sistema y las apps. Incluso con ese permiso, a veces macOS no puede indicar si el icono está visible. En ese caso, Disbar muestra un signo de interrogación y vuelve a intentar ocultar el icono si el registro indica que ha aparecido hace poco. Sin ese permiso, Disbar usa el registro de macOS para quitar el icono al iniciar sesión, al reactivar el Mac y cuando se reinicia MenuBarAgent, pero no puede comprobar la pantalla.

### Desinstalación

Abre Disbar y elige **Disbar › Desinstalar Disbar…**. Disbar restaura los ajustes de la barra de menús y de las actividades en directo que guardó antes de cambiarlos, se quita de Ítems de inicio y se mueve a la Papelera. Después puedes retirarle el acceso en **Ajustes del Sistema › Privacidad y seguridad**.

## ¿Por qué?

En macOS 27.3 y versiones posteriores, las apps con el permiso **Anulación de las protecciones del sistema y las apps** (antes llamado _Accesibilidad_) activan una actividad en directo permanente, o una píldora en la Dynamic Island de los MacBook Pro compatibles. A algunos esta verruga de la interfaz les parece fea, y a otros, ofensiva. Aunque desactives la actividad en directo de cada app en Ajustes del Sistema, macOS la sustituye por un icono fijo en la barra de menús que pertenece a `AXVisualSupportAgent` y que no se puede ocultar con los ajustes normales de macOS.

> [!NOTE]
> ¡Eh, Apple! ¡Hazle un [Sherlock](https://en.wikipedia.org/wiki/Sherlock_(software)#Sherlocked_as_a_term) a esta app, por favor! (Es decir: incluye su función en macOS y haz que deje de ser necesaria).

### Cómo funciona Disbar

Disbar cambia por ti dos ajustes de macOS: uno oculta la actividad en directo y el otro quita de la barra de menús el icono que la sustituye. Son ajustes que podrías cambiar tú si macOS tuviera un interruptor para ellos. Disbar funciona discretamente en segundo plano y vuelve a cambiarlos si macOS activa de nuevo el indicador, por ejemplo tras un reinicio o cuando otra app empieza a usar la anulación de protecciones.

**Por qué es seguro**

- La protección de la integridad del sistema (SIP) sigue activada. Disbar no modifica archivos del sistema ni instala nada fuera de su propia app.
- Disbar solo toca los ajustes de estos dos indicadores. Los modos de concentración, Reloj, el Centro de notificaciones y las actividades en directo de otras apps siguen funcionando con normalidad.
- Disbar guarda primero los ajustes originales. **Disbar › Desinstalar Disbar…** los restaura.
- Ajustes del Sistema sigue mostrando qué apps tienen permitida la anulación de protecciones, así que siempre puedes comprobarlo ahí.

**Qué necesita**

- macOS 27.3 o posterior en un Mac con Apple Silicon.
- Acceso a dos ubicaciones de ajustes. Las eliges una a una durante la configuración, y macOS da acceso a Disbar solo a esas dos. No hace falta el acceso total al disco.
- Opcional: la Anulación de las protecciones del sistema y las apps para el propio Disbar, para que pueda ver la barra de menús y confirmar que el icono ha desaparecido.

<details>
<summary><strong>Los detalles para frikis</strong></summary>

- **Ocultar la actividad en directo:** llama a `_AXAPIUsageSetLiveActivityHiddenForClient`, en `/usr/lib/libAccessibility.dylib`, para cada app que macOS registra como cliente de la anulación de protecciones: todas las apps o solo las de confianza. Con **Actividad en directo** para **Todas las apps**, Disbar solo deshace sus propios cambios. Mientras haya algo oculto, Disbar vigila la lista de macOS de apps que usan la anulación de protecciones, los nuevos “event taps” y el registro unificado público (los eventos de actividades en directo de `MenuBarAgent`) para detectar apps nuevas en uno o dos segundos, con una comprobación cada 15 segundos como respaldo.
- **Icono de la barra de menús para las apps que no son de confianza:** las actividades en directo siguen ocultas para todas las apps, y Disbar vuelve a mostrar el icono de la barra de menús solo mientras una app que no es de confianza usa la anulación de protecciones.
- **Ocultar el icono de la barra de menús:** usa `CFPreferences` para desactivar el elemento de estado de `AXVisualSupportAgent`, tanto en las preferencias generales del usuario como en las específicas de ese Mac. En la lista `trackedApplications` del Centro de control, Disbar cambia solo `isAllowed` en una entrada existente y conserva el resto de sus ajustes. `MenuBarAgent` ignora ese ajuste cuando crea un icono nuevo, como hace al reactivar el Mac, desbloquearlo o iniciar sesión. Solo obedece un cambio de permitido a no permitido hecho después, que interpreta como si el usuario hubiera quitado el icono, así que no hace falta arrastrarlo con ⌘. Por eso, mientras no hay icono, Disbar deja la entrada como permitida, y la marca como no permitida en cuanto el registro unificado muestra que `MenuBarAgent` está creando uno, normalmente antes de que se dibuje. Si ya hay un icono visible, Disbar lo marca un momento como permitido y luego otra vez como no permitido. Al salir de Disbar, la entrada queda como no permitida. Si tiene permitida la anulación de protecciones, Disbar comprueba la barra de menús directamente (Accesibilidad). Si no, observa en el registro unificado los eventos de escena de los elementos de estado de `MenuBarAgent` y toma como confirmación que las escenas del icono se eliminen del registro tras el cambio. Es un indicio sólido, pero no equivale a mirar la pantalla, y por eso la ventana dice que “no puede confirmar” si está oculto.
- **Acceso a solo dos ubicaciones de ajustes:** macOS protege las dos. Al elegir cada una en un panel de apertura dentro de Disbar, este obtiene acceso solo a ese archivo o carpeta, y la carpeta del Centro de control recibe además el permiso de macOS para los datos de otras apps. macOS recuerda ambas, y Disbar guarda también un marcador con ámbito de seguridad (“security-scoped bookmark”) para cada una. Las preferencias de AXVisualSupportAgent específicas de ese Mac no necesitan permiso.
- **Todo lo demás sigue funcionando:** los modos de concentración, las actividades en directo de otras apps y el acceso al Centro de notificaciones desde el reloj funcionan con normalidad.
- **SIP sigue activada:** Disbar nunca modifica archivos del sistema ni requiere desactivar la protección de la integridad del sistema.

</details>

## Instalar con Homebrew

```bash
brew trust stuible/tap   # las versiones recientes de Homebrew piden confiar una vez en los taps de terceros
brew install --cask stuible/tap/disbar
```

Después, abre Disbar desde Aplicaciones y sigue los pasos de configuración de más arriba. Disbar se actualiza solo, así que no necesitas `brew upgrade`. Para quitarlo, usa `brew uninstall --cask disbar`.

## Abrir Disbar sin su ventana

**Abrir al iniciar sesión** ya inicia Disbar en segundo plano. Si lo inicias de otra forma, como con un script u otro lanzador, usa siempre este comando:

```bash
open -gn -a Disbar --args --background
```

Si Disbar ya está abierto, el comando no toca su ventana. Para ver la ventana, abre Disbar de la forma habitual.

Si usabas el comando anterior, añade `-gn` a tu script. `-g` mantiene Disbar en segundo plano y `-n` garantiza que macOS pase `--background` a un proceso nuevo. Ese proceso se cierra si Disbar ya está abierto. Sin `-n`, macOS puede descartar el argumento y abrir la ventana.

## Ayuda a traducir Disbar

Añade tu idioma, o mejora uno que Disbar ya tenga, con una pull request. Todo el texto está en un solo archivo y no necesitas Xcode. **[Cómo traducir Disbar (en inglés)](../Localization/README.md)**

## Compilar desde el código fuente (desarrolladores)

### Requisitos

- **macOS 27.3 o posterior** (Apple Silicon)
- **Xcode 27.3 o posterior**, seleccionado con `xcode-select`. Las Command Line Tools por sí solas no pueden compilar el código SwiftUI de Disbar ni sus traducciones.
  - `build.sh` descarga [Sparkle](https://sparkle-project.org) (se usa para las actualizaciones automáticas) en `Vendor/` la primera vez que se ejecuta.
  - `build.sh` compila el paquete de Icon Composer para macOS 27 (`Assets/AppIcon.icon`) y las traducciones (`Localization/Localizable.xcstrings`) y los incluye en la app.

### Compilar y ejecutar en tu Mac

```bash
git clone https://github.com/stuible/disbar.git
cd disbar
chmod +x build.sh
./build.sh
```

Copia la app compilada a `/Applications` y ábrela:

```bash
rm -rf /Applications/Disbar.app
ditto build/Disbar.app /Applications/Disbar.app
open /Applications/Disbar.app
```

### Firma de código y permisos persistentes

`build.sh` busca automáticamente una identidad de firma en tu llavero, en este orden (también puedes indicarla con `SIGN_IDENTITY="Your Cert" ./build.sh`):

1. `Developer ID Application:` firma con `--options runtime --timestamp` (lista para notarizar).
2. `Apple Development:` conserva el permiso **Anulación de las protecciones del sistema y las apps** entre compilaciones locales.
3. Ad hoc (`-`): alternativa si no hay ningún certificado instalado (macOS pedirá volver a conceder el permiso después de cada compilación).

macOS vincula el acceso a archivos y el permiso de anulación de protecciones de Disbar a su identidad de firma y a su identificador de paquete. Para probar la configuración desde cero sin tocar los permisos de una copia instalada, copia la app compilada a una ruta que contenga `/build/` (desde cualquier otro sitio, Disbar propone moverse a Aplicaciones), asígnale otro `CFBundleIdentifier` y vuelve a firmarla ad hoc. Las copias ad hoc ocultan y muestran el icono de la barra de menús más despacio que una versión firmada en /Applications, así que comprueba la velocidad con una versión firmada.

### Notarizar manualmente una versión

Si tienes un certificado `Developer ID Application` y un perfil de llavero de `notarytool` configurado:

```bash
./build.sh
ditto -c -k --sequesterRsrc --keepParent build/Disbar.app /tmp/Disbar-notary.zip
xcrun notarytool submit /tmp/Disbar-notary.zip --keychain-profile "YOUR_PROFILE" --wait
xcrun stapler staple build/Disbar.app
spctl --assess --type execute --verbose=4 build/Disbar.app
```

## Créditos

- **Ocultar el icono de la barra de menús:** [u/JBMLHHT](https://www.reddit.com/user/JBMLHHT/) encontró el ajuste `NSStatusItem VisibleCC Item-0` en [este hilo de r/MacOSBeta](https://www.reddit.com/r/MacOSBeta/comments/1yalagn/), con un comando actualizado que [compartió @itspdfu](https://x.com/itspdfu/status/2127992406125498643). El script para la lista `trackedApplications` del Centro de control procede del hilo de [r/MacOSBeta](https://www.reddit.com/r/MacOSBeta/) sobre macOS 27.3 RC.
- **Acceso sin acceso total al disco:** [NoLive (`syscl/NoLive`)](https://github.com/syscl/NoLive), de [@syscl](https://github.com/syscl), demostró que se puede conceder acceso archivo por archivo. [@Ein-Tim](https://github.com/Ein-Tim) nos lo dio a conocer, y [@adinklotz](https://github.com/adinklotz) pidió permisos más limitados en [#11](https://github.com/stuible/disbar/issues/11).
- **Detectar nuevas actividades en directo:** el uso del registro unificado se inspira en [Dimble (`fif7y/dimble`)](https://github.com/fif7y/dimble).
- **Actualizaciones automáticas:** [Sparkle](https://sparkle-project.org).

## Licencia

[MIT](../LICENSE)
