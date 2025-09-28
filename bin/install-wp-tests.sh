#!/usr/bin/env bash

if [ $# -lt 3 ]; then
    echo "usage: $0 <db-name> <db-user> <db-pass> [db-host] [wp-version]"
    exit 1
fi

DB_NAME=$1
DB_USER=$2
DB_PASS=$3
DB_HOST=${4:-127.0.0.1:3306}
WP_VERSION=${5:-latest}

WP_TESTS_DIR=${WP_TESTS_DIR:-/tmp/wordpress-tests-lib}
WP_CORE_DIR=${WP_CORE_DIR:-/tmp/wordpress}

set -ex

download() {
    if [ -n "$(which curl)" ]; then
        curl -L -s "$1" -o "$2" || { echo "Error downloading $1"; exit 1; }
    elif [ -n "$(which wget)" ]; then
        wget -nv -O "$2" "$1" || { echo "Error downloading $1"; exit 1; }
    else
        echo "Neither curl nor wget found. Please install one."
        exit 1
    fi
}

install_wp() {
    mkdir -p "$WP_CORE_DIR"
    download "https://wordpress.org/wordpress-$WP_VERSION.tar.gz" "/tmp/wordpress.tar.gz"
    tar --strip-components=1 -xz -f "/tmp/wordpress.tar.gz" -C "$WP_CORE_DIR"
    rm -f "/tmp/wordpress.tar.gz"
}

install_test_suite() {
    mkdir -p "$WP_TESTS_DIR"
    if [ ! -d "$WP_TESTS_DIR/includes" ]; then
        svn co --quiet https://develop.svn.wordpress.org/trunk/tests/phpunit/includes/ "$WP_TESTS_DIR/includes"
    fi
    if [ ! -d "$WP_TESTS_DIR/data" ]; then
        svn co --quiet https://develop.svn.wordpress.org/trunk/tests/phpunit/data/ "$WP_TESTS_DIR/data"
    fi
    if [ ! -f "$WP_TESTS_DIR/wp-tests-config.php" ]; then
        download "https://develop.svn.wordpress.org/trunk/wp-tests-config-sample.php" "$WP_TESTS_DIR/wp-tests-config.php"
        sed -i '' "s:dirname(__FILE__) . '/src/':\'$WP_CORE_DIR/\':" "$WP_TESTS_DIR/wp-tests-config.php"
        sed -i '' "s/youremptytestdbnamehere/$DB_NAME/" "$WP_TESTS_DIR/wp-tests-config.php"
        sed -i '' "s/yourusernamehere/$DB_USER/" "$WP_TESTS_DIR/wp-tests-config.php"
        sed -i '' "s/yourpasswordhere/$DB_PASS/" "$WP_TESTS_DIR/wp-tests-config.php"
        sed -i '' "s|localhost|${DB_HOST%%:*}|" "$WP_TESTS_DIR/wp-tests-config.php"
    fi
}

install_db() {
    mysqladmin create "$DB_NAME" --user="$DB_USER" --password="$DB_PASS" --host="${DB_HOST%%:*}" --port="${DB_HOST##*:}" || true
}

install_wp
install_test_suite
install_db