import 'app_settings.dart';

class Commands {
  static const String logFile = '~/dedsecweb_logs/latest.log';
  static const String helperInit = 'mkdir -p ~/dedsecweb_logs && date > \$log_file';

  static String setup(AppSettings settings) {
    return '''
mkdir -p ~/dedsecweb_logs
log_file=$logFile
echo "Starting setup..." > \$log_file

# Install packages
pkg update -y >> \$log_file 2>&1
pkg install php mariadb wget unzip net-tools -y >> \$log_file 2>&1

# Init MariaDB
if [ ! -d "/data/data/com.termux/files/usr/var/lib/mysql/mysql" ]; then
    echo "Initializing MariaDB..." >> \$log_file
    mariadb-install-db >> \$log_file 2>&1
fi

# Setup Doc Root
mkdir -p "${settings.docRoot}"
cd "${settings.docRoot}"

# Index file
if [ ! -f "index.php" ]; then
    echo "<?php echo '<h1>DedsecWeb PHP Server is running!</h1><p><a href=\\"/${settings.pmaFolder}/\\">phpMyAdmin</a></p>'; ?>" > index.php
fi

# phpMyAdmin
if [ ! -d "${settings.pmaFolder}" ]; then
    echo "Downloading phpMyAdmin..." >> \$log_file
    wget https://www.phpmyadmin.net/downloads/phpMyAdmin-latest-all-languages.zip -O pma.zip >> \$log_file 2>&1
    unzip pma.zip >> \$log_file 2>&1
    mv phpMyAdmin-*-all-languages "${settings.pmaFolder}"
    rm pma.zip
    
    cd "${settings.pmaFolder}"
    cp config.sample.inc.php config.inc.php
    SECRET=\$(head -c 32 /dev/urandom | base64 | sed 's/[^a-zA-Z0-9]//g')
    sed -i "s/\\\$cfg\\['blowfish_secret'\\] = '';/\\\$cfg\\['blowfish_secret'\\] = '\$SECRET';/" config.inc.php
    sed -i "s/\\\$cfg\\['Servers'\\]\\[\\\$i\\]\\['host'\\] = 'localhost';/\\\$cfg\\['Servers'\\]\\[\\\$i\\]\\['connect_type'\\] = 'socket';\\n\\\$cfg\\['Servers'\\]\\[\\\$i\\]\\['socket'\\] = '${settings.dbSocket}';/" config.inc.php
    sed -i "s/\\\$cfg\\['Servers'\\]\\[\\\$i\\]\\['AllowNoPassword'\\] = false;/\\\$cfg\\['Servers'\\]\\[\\\$i\\]\\['AllowNoPassword'\\] = true;/" config.inc.php
fi

echo "Setup completed successfully!" >> \$log_file
''';
  }

  static String startDb() {
    return '''
mkdir -p ~/dedsecweb_logs
echo "Starting MariaDB..." > $logFile
mariadbd-safe >> $logFile 2>&1 &
sleep 2
echo "MariaDB start command issued." >> $logFile
''';
  }

  static String stopDb() {
    return '''
echo "Stopping MariaDB..." > $logFile
pkill mariadbd || echo "MariaDB not running" >> $logFile
killall mariadbd || true
echo "MariaDB stopped." >> $logFile
''';
  }

  static String startPhp(AppSettings settings) {
    return '''
mkdir -p ~/dedsecweb_logs
echo "Starting PHP Server..." > $logFile
cd "${settings.docRoot}"
php -S 127.0.0.1:${settings.port} >> $logFile 2>&1 &
echo "PHP Server running on 127.0.0.1:${settings.port}" >> $logFile
''';
  }

  static String stopPhp(AppSettings settings) {
    return '''
echo "Stopping PHP Server..." > $logFile
pkill -f "php -S 127.0.0.1:${settings.port}" || echo "PHP not running" >> $logFile
echo "PHP Server stopped." >> $logFile
''';
  }

  static String startAll(AppSettings settings) {
    return startDb() + "\\n" + startPhp(settings);
  }

  static String stopAll(AppSettings settings) {
    return stopPhp(settings) + "\\n" + stopDb();
  }
}
