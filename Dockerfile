# Utilise une image PHP officielle avec Apache
FROM php:8.4-apache

# Installation des extensions système et PHP indispensables à Symfony
RUN apt-get update && apt-get install -y \
    libicu-dev \
    libzip-dev \
    zip \
    unzip \
    git \
    && docker-php-ext-configure intl \
    && docker-php-ext-install intl opcache pdo_mysql zip

# Activation du module de réécriture d'URL d'Apache (indispensable pour le routage de Symfony)
RUN a2enmod rewrite

# On force Apache à pointer sur le dossier /public au lieu de la racine
ENV APACHE_DOCUMENT_ROOT /var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

# Récupération de l'outil Composer directement depuis son image officielle
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Définition du dossier de travail
WORKDIR /var/www/html

# Copie de l'ensemble des fichiers du projet dans le conteneur
COPY . .

# Définition des variables d'environnement pour optimiser Symfony en production
ENV APP_ENV=prod
ENV COMPOSER_ALLOW_SUPERUSER=1

# Installation des dépendances PHP (sans les outils de développement) et optimisation de l'Autoloader
RUN composer install --no-dev --optimize-autoloader

# Nettoyage et attribution des permissions pour que Apache puisse lire/écrire (notamment dans var/cache et var/log)
RUN chown -R www-data:www-data /var/www/html

EXPOSE 80
