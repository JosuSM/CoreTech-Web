#!/usr/bin/env node

/**
 * CoreTech-Web Startup Script (Universal - Works on all systems)
 * Usage: node start.js
 */

const { spawn, execSync } = require('child_process');
const path = require('path');
const fs = require('fs');
const readline = require('readline');

const rl = readline.createInterface({
  input: process.stdin,
  output: process.stdout
});

const projectDir = __dirname;
const isWindows = process.platform === 'win32';
let useDockerGroupShell = false;

console.log('\n================================');
console.log('  CoreTech-Web Startup Script');
console.log('================================\n');

function execDockerCommand(args) {
  if (useDockerGroupShell) {
    return execSync(`sg docker -c "docker ${args.join(' ')}"`, { stdio: 'pipe' });
  }

  return execSync(`docker ${args.join(' ')}`, { stdio: 'pipe' });
}

function spawnDockerCommand(args, options = {}) {
  if (useDockerGroupShell) {
    return spawn('sg', ['docker', '-c', `docker ${args.join(' ')}`], options);
  }

  return spawn('docker', args, options);
}

// Check if Docker is installed
function checkDocker() {
  try {
    execSync('docker --version', { stdio: 'ignore' });
  } catch {
    console.error('[ERROR] Docker is not installed!');
    console.error('Please install Docker from: https://docs.docker.com/get-docker/\n');
    return false;
  }

  try {
    execDockerCommand(['info']);
  } catch (error) {
    const details = String(error.stderr || error.message || '').toLowerCase();
    if (!isWindows && (details.includes('permission denied') || details.includes('docker.sock'))) {
      try {
        execSync('sg docker -c "docker info"', { stdio: 'pipe' });
        useDockerGroupShell = true;
        console.log('[OK] Docker is available');
        console.log('Using "sg docker" because this session has not refreshed docker group access yet.\n');
      } catch {
        console.error('[ERROR] Docker daemon is not accessible.');
        console.error('Your user does not have permission to access /var/run/docker.sock.');
        console.error('On Linux, run: sudo usermod -aG docker $USER');
        console.error('Then sign out and sign back in before retrying.\n');
        return false;
      }
    } else {
      console.error('[ERROR] Docker daemon is not accessible.');
      console.error('Make sure Docker Desktop or the Docker daemon is running.\n');
      return false;
    }
  }

  try {
    execDockerCommand(['compose', 'version']);
    if (!useDockerGroupShell) {
      console.log('[OK] Docker is available');
    }
    return true;
  } catch {
    console.error('[ERROR] Docker Compose is not available.');
    console.error('Install the Docker Compose plugin and try again.\n');
    return false;
  }
}

// Export database
function exportDb() {
  const backupsDir = path.join(projectDir, 'backups');
  if (!fs.existsSync(backupsDir)) {
    fs.mkdirSync(backupsDir);
  }

  const timestamp = new Date().toISOString().replace(/[:.T]/g, '-').slice(0, 19);
  const filename = `coretech_${timestamp}.sql`;
  const filepath = path.join(backupsDir, filename);

  console.log(`\nA exportar base de dados para backups/${filename}...\n`);

  try {
    const dump = execDockerCommand(['exec', 'coretech-db', 'mysqldump', '-uroot', '-proot', 'CoreTech']);
    fs.writeFileSync(filepath, dump);
    console.log(`[OK] Exportação concluída: backups/${filename}\n`);
    console.log('Para importar noutro dispositivo:');
    console.log(`  node start.js  (opção 4)`);
    console.log(`  make db-import FILE=backups/${filename}\n`);
  } catch {
    console.error('[ERROR] Falha na exportação.');
    console.error('        Certifique-se de que o contentor coretech-db está em execução (opção 1).\n');
  }
  rl.close();
}

// Import database
function importDb() {
  rl.question('\nCaminho do ficheiro SQL a importar: ', (input) => {
    const resolvedPath = path.resolve(input.trim());

    if (!fs.existsSync(resolvedPath)) {
      console.error(`[ERROR] Ficheiro não encontrado: ${resolvedPath}\n`);
      rl.close();
      return;
    }

    console.log(`\nA importar ${path.basename(resolvedPath)}...\n`);

    try {
      const sql = fs.readFileSync(resolvedPath);
      const proc = spawnDockerCommand(
        ['exec', '-i', 'coretech-db', 'mysql', '-uroot', '-proot', 'CoreTech'],
        { cwd: projectDir, stdio: ['pipe', 'inherit', 'inherit'] }
      );
      proc.stdin.write(sql);
      proc.stdin.end();
      proc.on('close', (code) => {
        if (code === 0) {
          console.log('\n[OK] Importação concluída.\n');
        } else {
          console.error('[ERROR] A importação falhou. Verifique se o contentor está em execução (opção 1).\n');
        }
        rl.close();
      });
    } catch {
      console.error('[ERROR] Erro ao ler o ficheiro ou contactar o contentor.\n');
      rl.close();
    }
  });
}

// Show menu
function showMenu() {
  console.log('\nO que pretende fazer?\n');
  console.log('1) Iniciar com Docker (recomendado) - inclui MySQL, API e Frontend');
  console.log('2) Arranque manual - inicia os serviços separadamente');
  console.log('3) Exportar base de dados (cópia de segurança para outro dispositivo)');
  console.log('4) Importar base de dados (restaurar ficheiro de cópia de segurança)\n');

  rl.question('Selecione a opção (1, 2, 3 ou 4): ', (choice) => {
    if (choice === '1') {
      startWithDocker();
    } else if (choice === '2') {
      startManual();
    } else if (choice === '3') {
      exportDb();
    } else if (choice === '4') {
      importDb();
    } else {
      console.error('[ERROR] Opção inválida. Selecione 1, 2, 3 ou 4.');
      process.exit(1);
    }
  });
}

// Start with Docker
function startWithDocker() {
  console.log('\nStarting CoreTech-Web with Docker Compose...\n');
  
  const docker = spawnDockerCommand(['compose', 'up', '--build', '-d'], {
    cwd: projectDir,
    stdio: 'inherit'
  });

  docker.on('close', (code) => {
    if (code === 0) {
      setTimeout(() => {
        console.log('\n================================');
        console.log('  [OK] CoreTech-Web is running!');
        console.log('================================\n');
        console.log('Frontend:       http://localhost:5173');
        console.log('API:            http://localhost:4000/api');
        console.log('MySQL:          localhost:3307 (root/root)\n');
        console.log('View logs:      docker compose logs -f');
        console.log('Stop:           docker compose down\n');
        rl.close();
      }, 3000);
    } else {
      console.error('[ERROR] Failed to start Docker Compose.');
      console.error('Check the Docker output above for the specific container or permission error.');
      process.exit(1);
    }
  });
}

// Start manual
function startManual() {
  console.log('\nStarting services manually...\n');

  const backendDir = path.join(projectDir, 'backend');
  const frontendDir = path.join(projectDir, 'frontend');

  // Start backend
  console.log('Starting Backend (API on port 4000)...');
  if (!fs.existsSync(path.join(backendDir, 'node_modules'))) {
    try {
      execSync('npm install', { cwd: backendDir, stdio: 'ignore' });
    } catch {
      console.warn('[WARN] Backend npm install had issues');
    }
  }

  const backendProcess = spawn('npm', ['run', 'dev'], {
    cwd: backendDir,
    stdio: 'inherit',
    shell: true
  });

  setTimeout(() => {
    // Start frontend
    console.log('Starting Frontend (on port 5173)...');
    if (!fs.existsSync(path.join(frontendDir, 'node_modules'))) {
      try {
        execSync('npm install', { cwd: frontendDir, stdio: 'ignore' });
      } catch {
        console.warn('[WARN] Frontend npm install had issues');
      }
    }

    const frontendProcess = spawn('npm', ['run', 'dev'], {
      cwd: frontendDir,
      stdio: 'inherit',
      shell: true
    });

    console.log('\n================================');
    console.log('  [OK] Services are starting!');
    console.log('================================\n');
    console.log('Frontend:       http://localhost:5173');
    console.log('API:            http://localhost:4000/api\n');
    console.log('Press Ctrl+C to stop all services...\n');

    const cleanup = () => {
      backendProcess.kill();
      frontendProcess.kill();
      process.exit(0);
    };

    process.on('SIGINT', cleanup);
    process.on('SIGTERM', cleanup);
  }, 2000);
}

// Main
if (checkDocker()) {
  rl.on('close', () => process.exit(0));
  showMenu();
} else {
  process.exit(1);
}
