# Coco MiPlugin

1) This is a boilerplate. In order to create your own plugin from here you need to ask an LLM or IDE for:

```
This is a boilerplate plugin for WordPress. the current plugin name is 'Coco MiPlugin' and the slug is 'coco-miplugin'.
I want to create a new plugin, with
- New Plugin Name:
- New Plugin Slug:
Look for all the occurrences and replace them for the new plugin.
```

2) Then run
```
npm install
composer install
```

3) Then look for occurrences **TODELETE** and decide if you keep it or delete it


4) Modify the cursor rules for your project.
Modify the description of this plugin in
this **README.md**
**AI-AGENT.md**
**WARP.md**, **GEMINI.md**, **CLAUDE.md** etc

5) Check commands than need to work ok:
```
node ./bin/build-plugin.js
node ./bin/version-increment.js
npm run start
```

# PHPCS

Installed Alleys PHPCS standards, which uses WordPress VIP.
Installed PHPStan too.

**SETUP using Local de Flywheel**

You need to have MySQL installed in your computer
And svn and curl as well, to download the latest version of WP into a tmp folder

Edit
	`bin/install-wp-tests.sh`
Find `WP_CORE_DIR=${WP_CORE_DIR:-/Users/alvaroblancocobian/LocalSites/vandvoyage/app/public}`
And replace it with your path to your plugin.

`
chmod +x bin/install-wp-tests.sh
rm -rf /tmp/wordpress/*
bash bin/install-wp-tests.sh wordpress_tests root root 127.0.0.1:3306 latest
`

Ensure that the credentials root and password are the correct one for your MySQL installation

You should see **wordpress_tests**

Edit wp-config.php, with nano or vscode:
`code /tmp/wordpress-tests-lib/wp-tests-config.php`

Ensure that your values for
```
define( 'ABSPATH', '/tmp/wordpress/' );

define( 'DB_NAME', 'wordpress_tests' );
define( 'DB_USER', 'root' ); // Or whatever user you use
define( 'DB_PASSWORD', 'password' );  // Ensure it's 'password' as you used
define( 'DB_HOST', '127.0.0.1:3306' );
```


NOW YOU CAN RUN THE PHPUNIT COMMAND

> WP_PHPUNIT__TESTS_CONFIG=$PWD/phpunit.xml composer run punit

# PHPSTAN

@TODO:
I had problems creating a centralized php with types that I can reuse and import.
I was not able to make it work, so sometimes I need to repeat relative complex types in every file.
Iused scanFiles in phpstan.neon, added the lines in composer.json, cleared the cache...\
`composer run analyze`

## commands
```
composer run lint .
composer run format .
composer analyze
npm run cs
npm run cbf
```

# PHPUNIT

Still not set up. WIP

```
npm run test:php
npm run test:php:watch
```
it uses wp-env run tests-wordpress ...

packages:
- `phpunit/phpunit`: ! important, version 9 max, or it will be incompatible with function inside teh tests.
Then we can access locally o inside the container to wp-content/plugins/coco-miplugin/vendor/bin/phpunit
- `yoast/phpunit-polyfills` it must be installed, and `wp-env run tests-wordpress` finds it automatically. When installed, it install phpunit, as it depends on it, but the version 12. We need to install phpunit ourselves, the version 9, so there are no incompatibilites.
- `spatie/phpunit-watcher`: for the phpUnit watcher, ran with `npm run test:php:watch`.
- ~~wp-phpunit/wp-phpunit~~: not needed, all the bootstrap is handled by `wp-env run tests-wordpress`

# TESTS PHP

## Useful WP CLI commands

...

## TRANSLATIONS (localization)

> Note: not tested

To create the .pot with all tranlatable strings, get into the container with

and
```
cd wp-content/plugins/coco-miplugin
wp i18n make-pot . languages/coco-miplugin.pot --domain=coco-miplugin
```
To make the translations you can use Poedit, opening `coco-miplugin-es_ES.po`, and update the catalogue from the .pot ( Translation > Update from POT File ).
Then translate what you want. To make the translations you can use Poedit, but I like to open the .po with VSCode, and translate the strings with IA, under the promt\
'for every empty msgstr, set the translation from msgid into italian.'.

Then, to create the .mo files, we need to run
```
wp i18n make-mo ./languages/
```
it takes a while to be created.
And for the `.json`, needed for the typescript tranlations:
```
wp i18n make-json ./languages/
```

