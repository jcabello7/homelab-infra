# Uso de direnv

1. Instala direnv en la VM de control (`sudo apt install direnv` o equivalente) y añade el hook en tu shell (`eval "$(direnv hook bash)"`).
2. Copia `.env.example` a `.env` en la raíz del repo y ajusta los valores.
3. Crea `.envrc` con el contenido:
   ```bash
   dotenv
   ```
4. Autoriza el archivo ejecutando `direnv allow` dentro del repositorio. Las variables se cargarán automáticamente al entrar en la carpeta.
5. Para valores sensibles considera usar `op run`, `gopass`, Doppler u otro gestor en lugar de dejar secretos en `.env`.
