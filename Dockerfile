# Imagen base con soporte vigente (php:7.4 y Debian 11 ya no reciben parches)
FROM php:8.3-apache
COPY BASICA/ /var/www/html/
RUN chown -R www-data:www-data /var/www/html
EXPOSE 80
# Apache se inicia al correr el contenedor (entrypoint de la imagen base)
