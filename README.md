## Despliegue con Docker

Para esta práctica he utilizado mi proyecto Symfony del carrito de la compra. El objetivo ha sido conseguir que toda la aplicación funcione con Docker y que se pueda acceder mediante HTTPS.

### Requisitos

- Tener Docker y Docker Compose instalados.
- Tener Docker Desktop arrancado.
- Tener disponibles los puertos 80 y 443.

### Contenedores utilizados

El proyecto está dividido en tres contenedores:

- **db:** utiliza MariaDB 11.4 para gestionar la base de datos.
- **symfony-app:** ejecuta la aplicación Symfony mediante PHP-FPM con un usuario sin privilegios.
- **proxy:** utiliza Nginx para gestionar las peticiones del navegador y redirigir de HTTP a HTTPS.

### Configuración

Primero tenemos que crear el archivo `.env.docker` a partir de la plantilla:

```powershell
Copy-Item .env.docker.dist .env.docker
```

Después cambiamos las contraseñas y el secreto de la aplicación. Este archivo está incluido en el `.gitignore` para evitar que las contraseñas se suban a GitHub.

### Arrancar el proyecto

Para construir las imágenes y arrancar los contenedores:

```bash
docker compose up -d --build
```

Para comprobar que están funcionando:

```bash
docker compose ps
```

Una vez arrancados, podemos acceder desde el navegador a https://localhost.

El navegador mostrará un aviso de seguridad porque estamos utilizando un certificado autofirmado.

### Parar el proyecto

```bash
docker compose down
```

### Volúmenes

He utilizado tres volúmenes:

- `db_data`: guarda los datos de MariaDB.
- `uploads`: comparte los archivos entre Symfony y Nginx, siendo de solo lectura para Nginx.
- `certs`: guarda el certificado HTTPS para no tener que generarlo cada vez que arrancamos.

Las migraciones de Doctrine se ejecutan automáticamente al iniciar el contenedor de Symfony.

### Resultado final

Durante la práctica he tenido algunos problemas con la configuración de Docker Compose, el arranque de Nginx y la ruta principal de Symfony, pero he conseguido solucionarlos.

Finalmente, he comprobado que el carrito funciona correctamente mediante HTTPS, que las migraciones se ejecutan automáticamente y que los datos de MariaDB se mantienen aunque eliminemos y volvamos a crear los contenedores.