============================================================
             DOCKER APPLICATION — INSTALLATION & USAGE
============================================================


                         ENGLISH
------------------------------------------------------------

1. BEFORE YOU BEGIN
------------------------------------------------------------

Make sure Docker Desktop is installed and running. Wait until
Docker Desktop reports that the Docker Engine is running.


2. FIRST-TIME SETUP
------------------------------------------------------------

Run the following file once:

    ====SETUP====.bat

Wait until the script finishes and reports that the setup
completed successfully.

WHAT THE SETUP SCRIPT DOES:

    - Loads the required Docker images from local TAR files.
    - Starts the LocalAI container when needed.
    - Installs the LocalAI backend from the local archive.
    - Stops the LocalAI container after backend installation.

IF SETUP FAILS:

    - Check that Docker Desktop is running and the Docker
      Engine is ready.
    - Make sure the required files are present in data/images.
    - Read the console error. It may indicate a missing
      archive, a Docker/Compose problem, or a backend
      installation issue.
    - Fix the reported problem and run SETUP again.


3. STARTING THE APPLICATION
------------------------------------------------------------

Make sure Docker Desktop is running first.

Run:

    ====START====.bat

This script starts the Docker containers.

When the containers have started, open the application at:

    http://localhost:3080


4. STOPPING THE APPLICATION
------------------------------------------------------------

Make sure Docker Desktop is still running.

Run:

    ====STOP====.bat

This script stops the Docker containers.

NOTE:
Stopping the application does not remove Docker images or
persistent data volumes.


5. ADDING YOUR OWN GGUF MODELS
------------------------------------------------------------

IMPORTANT:

GGUF model files are NOT included in this repository.
You must download your own GGUF model separately and place
it in the localai/models/ folder before using the application.

A sample configuration for Qwen3.5-9B is already provided
in the repository.

The file Qwen3.5-9B-Q4_K_M.gguf is an EMPTY PLACEHOLDER,
not an actual model. It is included only to demonstrate
the expected filename and directory structure.

You MUST replace this placeholder with the actual GGUF
model file before using the model.


ADDING A MODEL:

1. Download your preferred GGUF model and copy it into:

       localai/models/

2. Replace the placeholder file
   Qwen3.5-9B-Q4_K_M.gguf with the actual model file.

   Alternatively, you can use another filename and update
   the model configuration accordingly.

3. A sample YAML configuration for Qwen3.5-9B is already
   provided. You can use it as a template or create your own
   YAML configuration file in the same folder.

   The YAML filename can be chosen freely, for example:

       qwen3-9b.yaml

4. Configure the model.

   EXAMPLE CONFIGURATION:

    backend: llama-cpp-backend

    context_size: 2048
    gpu_layers: 0
    mmap: true
    name: qwen3-9b
    options:
      - use_jinja: true
      - parallel: 1
    parameters:
      max_tokens: 1024
      model: Qwen3.5-9B-Q4_K_M.gguf
      repeat_last_n: 128
      repeat_penalty: 1.1
      temperature: 0.7
      top_k: 20
      top_p: 0.8
    pinned: true
    threads: 4

   IMPORTANT:
   The parameters.model value must exactly match the actual
   GGUF filename in localai/models/.

   The name value (qwen3-9b in this example) is the model
   identifier that will be used in LibreChat.

5. Open librechat.yaml in the project root folder.

6. Add the model identifier to the models.default list under
   the LocalAI custom endpoint.

   EXAMPLE CONFIGURATION:

    version: 1.3.19

    cache: true

    endpoints:
      custom:
        - name: "LocalAI"
          apiKey: "localai"
          baseURL: "http://localai:8080/v1"
          models:
            default:
              - "qwen3-9b"
              - "model name"
            fetch: false

   Replace "model name" with another model identifier if
   needed.

   The identifier in LibreChat must match the name value
   in the LocalAI model YAML configuration file.

7. Save both configuration files.

   Restart the application containers:

       ====STOP====.bat
       ====START====.bat

   This ensures that the updated configuration is loaded.


6. CONFIGURING DOCKER MEMORY (WINDOWS / WSL 2)
------------------------------------------------------------

To allow Docker Desktop to use up to the full amount of installed
physical RAM when it runs with the WSL 2 engine, run this file
from the project root:

    ====DOCKER-MEMORY====.bat

The batch file launches the PowerShell script:

    setup\скрипт.ps1

The script detects the installed RAM and updates:

    %UserProfile%\.wslconfig

It sets the WSL 2 memory limit to the detected amount, rounded
down to whole GB.

IMPORTANT:
    - This is an upper memory limit. It does not reserve or
      immediately allocate all installed RAM.
    - The limit is shared by the WSL 2 virtual machine and all
      WSL 2 distributions, not Docker alone.
    - This setting applies to Docker Desktop when it uses the
      WSL 2 engine. Hyper-V and Docker VMM use separate resource
      settings.
    - Before changing an existing .wslconfig, the script creates
      a timestamped backup.
    - Applying the setting requires restarting WSL. If you
      confirm the prompt, "wsl --shutdown" will stop WSL and
      running Docker containers. Start Docker Desktop again
      afterwards.


7. LICENSE
------------------------------------------------------------

This project is distributed under a custom license.

English license:

    LICENSE

============================================================
                    РУССКАЯ ВЕРСИЯ
============================================================


1. ПЕРЕД НАЧАЛОМ
------------------------------------------------------------

Убедитесь, что Docker Desktop установлен и запущен.

Дождитесь, пока Docker Engine полностью запустится.


2. ПЕРВОНАЧАЛЬНАЯ УСТАНОВКА
------------------------------------------------------------

При первой установке запустите файл:

    ====SETUP====.bat

Дождитесь завершения работы скрипта и сообщения об
успешной установке.

ЧТО ДЕЛАЕТ УСТАНОВЩИК:

    - Загружает необходимые Docker-образы из локальных
      TAR-архивов.
    - При необходимости запускает контейнер LocalAI.
    - Устанавливает backend LocalAI из локального архива.
    - После установки останавливает контейнер LocalAI.

ЕСЛИ УСТАНОВКА ЗАВЕРШИЛАСЬ ОШИБКОЙ:

    - Проверьте, что Docker Desktop запущен и Docker Engine
      готов к работе.
    - Убедитесь, что необходимые архивы находятся
      в папке data/images.
    - Прочитайте сообщение об ошибке в консоли. Оно может
      указывать на отсутствующий архив, проблему
      Docker/Compose или ошибку установки backend.
    - Исправьте указанную проблему и запустите
      ====SETUP====.bat повторно.


3. ЗАПУСК ПРИЛОЖЕНИЯ
------------------------------------------------------------

Перед запуском откройте Docker Desktop и дождитесь
полного запуска Docker Engine.

Запустите:

    ====START====.bat

Этот скрипт запустит Docker-контейнеры.

После запуска приложение будет доступно по адресу:

    http://localhost:3080


4. ОСТАНОВКА ПРИЛОЖЕНИЯ
------------------------------------------------------------

Docker Desktop должен оставаться запущенным.

Запустите:

    ====STOP====.bat

Этот скрипт остановит Docker-контейнеры.

ПРИМЕЧАНИЕ:
Остановка приложения не удаляет Docker-образы
и постоянные тома с данными.


5. ДОБАВЛЕНИЕ СОБСТВЕННЫХ GGUF-МОДЕЛЕЙ
------------------------------------------------------------

ВАЖНО:

Файлы GGUF-моделей НЕ входят в состав данного репозитория.

Для работы приложения необходимо самостоятельно скачать
подходящую GGUF-модель и поместить её в папку:

    localai/models/

В репозитории уже подготовлен пример конфигурации
для модели Qwen3.5-9B.

Файл Qwen3.5-9B-Q4_K_M.gguf является ПУСТЫМ ФАЙЛОМ-ЗАГЛУШКОЙ,
а не настоящей моделью.

Он добавлен исключительно для демонстрации ожидаемого имени
файла и структуры папок.

Перед использованием его ОБЯЗАТЕЛЬНО необходимо заменить
настоящим GGUF-файлом модели.


ДОБАВЛЕНИЕ МОДЕЛИ:

1. Скачайте подходящую GGUF-модель и поместите её в папку:

       localai/models/

2. Замените пустой файл-заглушку
   Qwen3.5-9B-Q4_K_M.gguf настоящей моделью.

   Также можно использовать другое имя файла, но в таком
   случае необходимо изменить его и в конфигурации модели.

3. В репозитории уже имеется пример YAML-конфигурации
   для Qwen3.5-9B.

   Вы можете использовать его как шаблон или создать
   собственный YAML-файл конфигурации в этой же папке.

   Имя YAML-файла можно выбрать самостоятельно, например:

       qwen3-9b.yaml

4. Настройте модель.

   ПРИМЕР КОНФИГУРАЦИИ:

    backend: llama-cpp-backend

    context_size: 2048
    gpu_layers: 0
    mmap: true
    name: qwen3-9b
    options:
      - use_jinja: true
      - parallel: 1
    parameters:
      max_tokens: 1024
      model: Qwen3.5-9B-Q4_K_M.gguf
      repeat_last_n: 128
      repeat_penalty: 1.1
      temperature: 0.7
      top_k: 20
      top_p: 0.8
    pinned: true
    threads: 4

   ВАЖНО:
   Значение parameters.model должно в точности совпадать
   с именем настоящего GGUF-файла в папке localai/models/.

   Значение name (qwen3-9b в данном примере) — это
   идентификатор модели, который будет использоваться
   в LibreChat.

5. Откройте файл librechat.yaml в корневой папке проекта.

6. Добавьте идентификатор модели в список models.default
   внутри пользовательского endpoint LocalAI.

   ПРИМЕР КОНФИГУРАЦИИ:

    version: 1.3.19

    cache: true

    endpoints:
      custom:
        - name: "LocalAI"
          apiKey: "localai"
          baseURL: "http://localai:8080/v1"
          models:
            default:
              - "qwen3-9b"
              - "model name"
            fetch: false

   Замените "model name" на идентификатор другой модели,
   если он нужен.

   Идентификатор в LibreChat должен совпадать со значением
   name в YAML-конфигурации модели LocalAI.

7. Сохраните оба файла конфигурации.

   Перезапустите контейнеры приложения:

       ====STOP====.bat
       ====START====.bat

   Это необходимо для применения обновлённой конфигурации.


7. НАСТРОЙКА ОПЕРАТИВНОЙ ПАМЯТИ DOCKER (WINDOWS / WSL 2)
------------------------------------------------------------

Чтобы разрешить Docker Desktop использовать до всего объёма
установленной оперативной памяти при работе через движок WSL 2,
запустите из корневой папки проекта:

    ====DOCKER-RAM====.bat

BAT-файл запускает PowerShell-скрипт:

    setup\dockerram.ps1

Скрипт определяет общий объём установленной ОЗУ и обновляет файл:

    %UserProfile%\.wslconfig

Параметр memory для WSL 2 устанавливается в соответствии
с обнаруженным объёмом ОЗУ с округлением вниз до целого ГБ.

ВАЖНО:
    - Это верхний лимит памяти, а не постоянное резервирование
      или немедленное выделение всей оперативной памяти.
    - Лимит распространяется на виртуальную машину WSL 2 и все
      дистрибутивы WSL 2, а не только на Docker.
    - Настройка применяется к Docker Desktop при использовании
      движка WSL 2. Для Hyper-V и Docker VMM используются
      отдельные настройки ресурсов.
    - Перед изменением существующего .wslconfig скрипт создаёт
      резервную копию с датой и временем.
    - Для применения настроек требуется перезапуск WSL.
      При подтверждении запроса команда "wsl --shutdown"
      остановит WSL и работающие Docker-контейнеры.
      После этого снова запустите Docker Desktop.


8. ЛИЦЕНЗИЯ
------------------------------------------------------------

Проект распространяется на условиях собственной лицензии.

Лицензия на русском языке:

    LICENSE_RU.txt


============================================================
                         END OF FILE
============================================================