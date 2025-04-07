# Aeternus War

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

 ### 2. Descarga Godot
  Descarga **Godot 4.4.1** o superior desde la [página oficial](https://godotengine.org/) (**se recomienda la versión básica**; no es necesaria la versión .NET ya que programaremos en GDScript, no con C#, pero también es compatible; si decides usar la versión .NET también necesitarás instalar el [SDK de .NET](https://dotnet.microsoft.com/es-es/download)).

  Una vez que tengas el archivo ZIP, descomprímelo y ejecuta el archivo `Godot_v4.4.1-stable-win64.exe` (con la versión que corresponda, asegúrate que en el nombre no incluya _console_) para abrir el programa.

 ### 3. Importa el proyecto desde Godot
  Con Godot abierto, desde la pantalla principal busca el botón **Importar** (usualmente alrededor de la esquina superior izquierda).

  Navega al directorio donde se encuentra el repositorio clonado (o la carpeta descomprimida del código descargado) y abre el archivo `project.godot`. Alternativamente, puedes seleccionar la carpeta raíz del proyecto (donde se encuentra este README), y detectará el proyecto igual.

  Al hacerlo, aparecerá una ventana confirmando que encontró un proyecto válido. Haz clic en **Importar** para abrir el proyecto.