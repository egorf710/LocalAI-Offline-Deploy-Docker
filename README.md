# DOCKER APPLICATION — INSTALLATION & USAGE

## ENGLISH

### 1. Before you begin

Make sure Docker Desktop is installed and running. Wait until Docker Desktop reports that the Docker Engine is running.

### 2. First-time setup

Run `====SETUP====.bat` once. Wait until the script finishes and reports that the setup completed successfully.

**What the setup script does:**
- Loads the required Docker images from the local TAR files.
- Starts the LocalAI container when needed.
- Installs the LocalAI backend from the local archive.
- Stops the LocalAI container after the backend installation.

**If setup fails:**
- Check that Docker Desktop is running and the Docker Engine is ready.
- Make sure the required files are present in `data/images`.
- Read the console error. It may indicate a missing archive, a Docker/Compose problem, or a backend installation issue.
- Fix the reported problem and run `====SETUP====.bat` again.

### 3. Starting the application

Make sure Docker Desktop is running first. Run `====START====.bat` to start the Docker containers.

When the containers have started, open the application at:

**http://localhost:3080**

### 4. Stopping the application

Make sure Docker Desktop is still running. Run `====STOP====.bat` to stop the Docker containers.

> Stopping the application does not remove Docker images or persistent data volumes.

### 5. Adding your own GGUF models

> **IMPORTANT:** GGUF model files are not included in this repository. You must download your own GGUF model separately and place it in `localai/models/` before using the application.
>
> A sample configuration for **Qwen3.5-9B** is already provided in the repository. The file `Qwen3.5-9B-Q4_K_M.gguf` is an empty placeholder file, not an actual model. It is included only to demonstrate the expected filename and directory structure. You must replace it with the actual GGUF model file.

1. Download your preferred GGUF model and copy it into the `localai/models/` folder.
2. Replace the placeholder `Qwen3.5-9B-Q4_K_M.gguf` with the actual model file, or use another filename and update the configuration accordingly.
3. A sample YAML configuration for Qwen3.5-9B is already provided. You can use it as a template or create your own YAML configuration file in the same folder. The YAML filename can be chosen freely; for example, `qwen3-9b.yaml`.
4. Configure the model. Example:

```yaml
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
```

Make sure that `parameters.model` exactly matches the actual GGUF filename in `localai/models/`. The `name` value (`qwen3-9b` in this example) is the model identifier that you will add to LibreChat.

5. Open `librechat.yaml` in the project root folder.
6. Add the model identifier to the `models.default` list under the LocalAI custom endpoint. For example:

```yaml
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
```

Replace `model name` with another model identifier if needed. The identifier in LibreChat must match the `name` value in the LocalAI model YAML file.

7. Save both files. Restart the application containers using `====STOP====.bat` and then `====START====.bat` so the configuration is reloaded.

### 6. Configuring Docker memory (Windows / WSL 2)

To allow Docker Desktop to use up to the full amount of installed physical RAM when it runs with the WSL 2 engine, run the following file from the project root:

`====DOCKER-MEMORY====.bat`

The batch file launches the PowerShell script `setup/скрипт.ps1`. The script detects the installed RAM and updates `%UserProfile%\\.wslconfig`, setting the WSL 2 `memory` limit to that amount (rounded down to whole GB).

**Important:**
- The setting is an upper memory limit; it does not reserve or immediately allocate all RAM.
- The limit is shared by the WSL 2 virtual machine and all WSL 2 distributions, not Docker alone.
- This configuration applies to Docker Desktop when it uses the WSL 2 engine. Docker Desktop using Hyper-V or Docker VMM has separate resource settings.
- The script creates a timestamped backup before changing an existing `.wslconfig`.
- Applying the change requires restarting WSL. If you confirm the prompt, `wsl --shutdown` will stop WSL and running Docker containers. Start Docker Desktop again afterwards.

### 7. License

This project is distributed under a custom license.

- [English License](LICENSE)

---

## РУССКАЯ ВЕРСИЯ

### 1. Перед началом

Убедитесь, что Docker Desktop установлен и запущен. Дождитесь, пока Docker Engine полностью запустится.

### 2. Первоначальная установка

При первой установке запустите `====SETUP====.bat` один раз. Дождитесь завершения работы скрипта и сообщения об успешной установке.

**Что делает установщик:**
- Загружает необходимые Docker-образы из локальных TAR-архивов.
- При необходимости запускает контейнер LocalAI.
- Устанавливает backend LocalAI из локального архива.
- После установки останавливает контейнер LocalAI.

**Если установка завершилась ошибкой:**
- Проверьте, что Docker Desktop запущен и Docker Engine готов к работе.
- Убедитесь, что необходимые архивы находятся в папке `data/images`.
- Прочитайте сообщение об ошибке в консоли. Оно может указывать на отсутствующий архив, проблему Docker/Compose или ошибку установки backend.
- Исправьте указанную проблему и запустите `====SETUP====.bat` повторно.

### 3. Запуск приложения

Перед запуском обязательно откройте Docker Desktop и дождитесь запуска Docker Engine.

Запустите `====START====.bat` — он запустит Docker-контейнеры.

После запуска приложение будет доступно по адресу:

**http://localhost:3080**

### 4. Остановка приложения

Docker Desktop должен оставаться запущенным. Запустите `====STOP====.bat`, чтобы остановить Docker-контейнеры.

> Остановка приложения не удаляет Docker-образы и постоянные тома с данными.

### 5. Добавление собственных GGUF-моделей

> **ВАЖНО:** Файлы GGUF-моделей не входят в состав данного репозитория. Для работы приложения необходимо самостоятельно скачать подходящую GGUF-модель и поместить её в папку `localai/models/`.
>
> В репозитории уже подготовлен пример конфигурации для модели **Qwen3.5-9B**. Файл `Qwen3.5-9B-Q4_K_M.gguf` является пустым файлом-заглушкой, а не настоящей моделью. Он добавлен исключительно для демонстрации ожидаемого имени файла и структуры папок. Перед использованием его необходимо заменить настоящим GGUF-файлом модели.

1. Скачайте подходящую GGUF-модель и поместите её в папку `localai/models/`.
2. Замените пустой файл-заглушку `Qwen3.5-9B-Q4_K_M.gguf` настоящей моделью. Если вы используете другое имя файла, обязательно измените его и в конфигурации.
3. В репозитории уже имеется пример YAML-конфигурации для Qwen3.5-9B. Вы можете использовать его как шаблон или создать собственный YAML-файл конфигурации в этой же папке. Имя YAML-файла можно выбрать самостоятельно, например `qwen3-9b.yaml`.
4. Настройте модель. Пример:

```yaml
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
```

Убедитесь, что значение `parameters.model` в точности совпадает с именем настоящего GGUF-файла в папке `localai/models/`. Значение `name` (`qwen3-9b` в примере) — это идентификатор модели, который необходимо добавить в LibreChat.

5. Откройте файл `librechat.yaml` в корневой папке проекта.
6. Добавьте идентификатор модели в список `models.default` внутри пользовательского endpoint LocalAI. Например:

```yaml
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
```

Замените `model name` на идентификатор другой модели, если он нужен. Идентификатор в LibreChat должен совпадать со значением `name` в YAML-конфигурации модели LocalAI.

7. Сохраните оба файла. Перезапустите контейнеры приложения: выполните `====STOP====.bat`, а затем `====START====.bat`, чтобы конфигурация перечиталась.

### 7. Настройка оперативной памяти Docker (Windows / WSL 2)

Чтобы разрешить Docker Desktop использовать до всего объёма установленной оперативной памяти при работе через движок WSL 2, запустите из корневой папки проекта:

`====DOCKER-RAM====.bat`

BAT-файл запускает PowerShell-скрипт `setup/dockerram.ps1`. Скрипт определяет общий объём установленной ОЗУ и обновляет файл `%UserProfile%\\.wslconfig`, устанавливая параметр `memory` для WSL 2 в соответствии с этим объёмом (значение округляется вниз до целого количества ГБ).

**ВАЖНО:**
- Указанное значение является верхним лимитом памяти, а не постоянным резервированием или немедленным выделением всей ОЗУ.
- Лимит распространяется на виртуальную машину WSL 2 и все дистрибутивы WSL 2, а не только на Docker.
- Настройка применяется к Docker Desktop, если он использует движок WSL 2. Для Docker Desktop с Hyper-V или Docker VMM используются отдельные настройки ресурсов.
- Перед изменением существующего `.wslconfig` скрипт создаёт резервную копию с датой и временем.
- Для применения настроек требуется перезапуск WSL. Если подтвердить запрос скрипта, команда `wsl --shutdown` остановит WSL и работающие Docker-контейнеры. После этого снова запустите Docker Desktop.

### 8. Лицензия

Проект распространяется на условиях собственной лицензии.

- [Лицензия на русском языке](LICENSE_RU.txt)