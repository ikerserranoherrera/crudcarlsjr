import 'dart:io';

void main() async {
  print('=======================================================');
  print('   Agente Interactivo para Enviar Proyecto a GitHub');
  print('=======================================================');

  // 1. Pedir el link del nuevo repositorio
  stdout.write('1. Ingresa el link del repositorio (Ej. https://github.com/usuario/repo.git): ');
  String? repoLink = stdin.readLineSync();
  if (repoLink == null || repoLink.trim().isEmpty) {
    print('❌ Error: El link del repositorio no puede estar vacío.');
    return;
  }

  // 2. Pedir el mensaje del commit
  stdout.write('2. Ingresa el mensaje del commit: ');
  String? commitMessage = stdin.readLineSync();
  if (commitMessage == null || commitMessage.trim().isEmpty) {
    print('❌ Error: El mensaje del commit no puede estar vacío.');
    return;
  }

  // 3. Pedir el nombre de la rama (por default 'main')
  stdout.write('3. Ingresa el nombre de la rama (presiona Enter para usar "main" por default): ');
  String? branchNameInput = stdin.readLineSync();
  String branchName = (branchNameInput == null || branchNameInput.trim().isEmpty) ? 'main' : branchNameInput.trim();

  print('\n-------------------------------------------------------');
  print('Resumen de la operación:');
  print('➔ Repositorio: $repoLink');
  print('➔ Commit:      "$commitMessage"');
  print('➔ Rama:        $branchName');
  print('-------------------------------------------------------\n');

  print('Ejecutando comandos...\n');

  // Ejecutar git init
  await _runCommand('git', ['init']);

  // Ejecutar git add .
  if (!await _runCommand('git', ['add', '.'])) return;

  // Ejecutar git commit
  if (!await _runCommand('git', ['commit', '-m', commitMessage])) return;

  // Establecer la rama principal
  if (!await _runCommand('git', ['branch', '-M', branchName])) return;

  // Configurar el remoto 'origin' (removemos por si ya existe uno distinto)
  await _runCommand('git', ['remote', 'remove', 'origin'], ignoreError: true);
  if (!await _runCommand('git', ['remote', 'add', 'origin', repoLink.trim()])) return;

  // Hacer el push
  print('\nSubiendo archivos a GitHub (esto puede tardar unos momentos)...');
  bool success = await _runCommand('git', ['push', '-u', 'origin', branchName]);

  if (success) {
    print('\n✅ ¡Repositorio enviado exitosamente a GitHub!');
  } else {
    print('\n❌ Hubo un error al subir los archivos. Revisa los mensajes de la consola arriba.');
  }
}

/// Función auxiliar para ejecutar procesos (comandos) en la terminal de forma asíncrona
Future<bool> _runCommand(String executable, List<String> arguments, {bool ignoreError = false}) async {
  print('> Ejecutando: $executable ${arguments.join(' ')}');
  try {
    var result = await Process.run(executable, arguments, runInShell: true);
    
    // Si hay salida exitosa (stdout), la imprimimos
    if (result.stdout.toString().trim().isNotEmpty) {
      print(result.stdout);
    }
    
    // Si hubo un error
    if (result.exitCode != 0) {
      if (!ignoreError) {
        print('Error en el comando:');
        print(result.stderr);
      }
      return false;
    }
    return true;
  } catch (e) {
    if (!ignoreError) {
      print('Excepción al ejecutar el comando: $e');
    }
    return false;
  }
}
