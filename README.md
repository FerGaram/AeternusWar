# Aeternus War

## Important Notice

This is a prototype of a 3D shooter video game, originally made as a college project.
Currently there are no plans to keep improving the project, so any future modifications will be made sporadically and without previous notice.

Therefore, expect this project to be somewhat buggy and unfinished, and for it to have no roadmap to fix or improve any aspect of it, unless otherwise stated.

___

## Aviso importante

Esto es un prototipo de un videojuego de disparos 3D, originalmente creado como un proyecto universitario.
Actualmente no hay planes de seguir mejorando el proyecto, así que cualquier modificación será hecha esporádicamente y sin previo aviso.

Por lo anterior, espere que este proyecto tenga algunos 'bugs' y no esté terminado, además de que no tenga una hoja de ruta para arreglar o mejorar cualquier aspecto de él, a menos que se indique lo contrario.

___

## Información del juego
 **Videojuego 3D de disparos en primera persona.**

 Videojuego de disparos 3D donde el jugador podrá ver su arma equipada en pantalla, la munición actual y la vida restante; contará con diferentes mapas para seleccionar, se tendrá un menú de configuración para que el usuario elija sus preferencias, y se espera que tenga un modo multijugador.

## Añadir proyecto a Godot
 ### 1. Obtener código del repositorio
  Clona el proyecto con el comando
  
  ```bash
  git clone https://github.com/FerGaram/AeternusWar
  ```

  o descarga el código en ZIP desde el [repositorio de GitHub](https://github.com/FerGaram/AeternusWar).

 ### 2. Descargar Blender
  Descarga el instalador de **Blender 4.4** o superior desde la [página oficial](https://www.blender.org/).

  Una vez tengas el archivo, instala el software y recuerda la ruta de instalación: puede que Godot lo pida más adelante para importar modelos 3D (la ruta de instalación por defecto es `C:\Program Files\Blender Foundation\Blender 4.4`, este último directorio con el número de versión instalado).

 ### 3. Descargar Godot
  Descarga **Godot 4.4.1** o superior desde la [página oficial](https://godotengine.org/) (**se recomienda la versión básica**; no es necesaria la versión .NET ya que programaremos en GDScript, no con C#, pero también es compatible; si decides usar la versión .NET también necesitarás instalar el [SDK de .NET](https://dotnet.microsoft.com/es-es/download)).

  Una vez que tengas el archivo ZIP, descomprímelo y ejecuta el archivo `Godot_v4.4.1-stable-win64.exe` (con la versión que corresponda, asegúrate que en el nombre no incluya _console_) para abrir el programa.

  - Para cambiar el idioma de la interfaz, en la pantalla principal haz clic en el botón **Configuración**, o **Settings** en inglés (en la esquina superior derecha), y selecciona el idioma que prefieras desde la primera lista desplegable de opciones; deberás reiniciar Godot para que los cambios surtan efecto.
  - Para las siguientes secciones se usarán los nombres de las opciones como aparecen en la versión en español (_[es] Spanish_).

  Para más información de Godot, ver la [documentación oficial de Godot](https://docs.godotengine.org/en/stable/).

 ### 4. Importar el proyecto desde Godot
  Con Godot abierto, desde la pantalla principal busca el botón **Importar** (usualmente alrededor de la esquina superior izquierda).

  Navega al directorio donde se encuentra el repositorio clonado (o la carpeta descomprimida del código descargado) y abre el archivo `project.godot`. Alternativamente, puedes seleccionar la carpeta raíz del proyecto (donde se encuentra este README), y detectará el proyecto igual.

  Al hacerlo, aparecerá una ventana confirmando que encontró un proyecto válido. Haz clic en **Importar** para abrir el proyecto.

 ### 5. Comprobar plugins activados
  Si los pasos anteriores se siguieron correctamente, deberías poder ver la ventana inicial de edición 3D. Además, los plugins de control de versiones (no utilizado, pero incluido en el proyecto) y de pruebas unitarias ya se encuentran activados.

  Para confirmar que así sea, dirígete a **Proyecto > Configuración del Proyecto...**, y en la nueva ventana desplegada, bajo la pestaña **Plugins** se deberán ver enlistados **Godot Git Plugin** y **GUT**. Solamente este último se verá activado, pero en realidad ambos ya se encuentran habilitados (intentar marcar la casilla de **Activado** en Godot Git Plugin no la hará cambiar y se mostrará una advertencia, pero no es importante; aunque parezca estar desactivado, este plugin sí se encuentra habilitado).

## Realizar pruebas unitarias con GUT (Godot Unit Testing)
 Las pruebas unitarias se realizarán con el plugin GUT visto anteriormente. Para esto se tiene una ruta específica para pruebas unitarias, que se puede ver en la ventana izquierda, bajo el directorio `res://test/unit`. Debería haber un archivo de prueba llamado **test_ejemplo.gd**, con un test ya preparado en su interior.

 Para ejecutar las pruebas unitarias primero debemos configurar GUT para que busque las pruebas en el directorio anterior.

 En la parte inferior veremos una serie de opciones, como **Salida**, **Depurador**, etc. Al final se encontrará la opción **GUT**; hacemos clic en dicha opción y se abrirá una nueva sección.
  
 Dentro de esta sección, del lado derecho veremos las opciones de configuración; nos desplazamos hacia abajo y llegamos a **Test Directories**, donde hay varios campos de texto con botones de tres puntos (**...**) a su derecha, e interruptores y un número a su izquierda.
  
 Para habilitar el directorio de pruebas, damos clic en el botón de tres puntos a la derecha del primer campo de texto (con número 0 a su izquierda), y navegamos a `test/unit`, y seleccionamos dicha carpeta; al seleccionarla, en el campo de texto debería aparecer `res://test/unit`, y el interruptor debe estar habilitado. En caso de que no sea así, podemos escribir la ruta manualmente haciendo clic al campo de texto.

 Además, nos aseguramos de marcar la casilla **Include Subdirs** que se encuentra arriba del campo de texto: de esta forma, si segmentamos las pruebas unitarias por carpetas dentro de `res://test/unit`, GUT las seguirá detectando.

 Una vez se haya habilitado el directorio, dentro de la sección de GUT, en la esquina superior izquierda damos clic al botón **Run All**. Si todo se configuró bien, debería aparecer una nueva ventana con una consola, marcando que todas las pruebas han pasado.

 Ahora se pueden añadir más pruebas conforme sean necesarias, y mientras se encuentren dentro del directorio `res://test/unit`, GUT las ejecutará automáticamente.
  
 Para más información de GUT y de las pruebas unitarias que se pueden hacer, ver la [documentación oficial de GUT](https://gut.readthedocs.io/en/latest/index.html).
