# TVS Chat Control System

TVS Chat Control System is a service management platform designed to control and orchestrate a locally deployed AI-powered chat application. The system integrates a web interface with a locally running Large Language Model (LLM) and provides centralized management of all services involved in the application environment.

The architecture combines several system-level technologies to enable controlled service orchestration, secure communication between components, and configurable external exposure of the application. A dedicated management daemon receives commands through a Unix Domain Socket and coordinates the execution of administrative operations.

The solution integrates multiple technologies including **Node.js**, **NGINX**, **systemd**, **C**, and **Bash scripting**, allowing the system to manage application services, configure reverse proxy behavior, and operate in different execution modes depending on the deployment scenario.

This approach provides a lightweight infrastructure layer capable of starting, stopping, configuring, and monitoring the system components while maintaining modularity and security.

---

# System Architecture

The solution is composed of several components working together:

- **Node.js Web Application**
- **Ollama LLM Engine**
- **NGINX Reverse Proxy**
- **Systemd Daemon Service**
- **Unix Domain Socket Communication**
- **Management Scripts**

The architecture allows centralized management of the application state through a dedicated service (`tvschatd`).


# Technologies Used

## Node.js
The frontend web application is implemented in **Node.js**, providing a chat interface that communicates with the Ollama API.

The application runs locally on:

```
127.0.0.1:54321
```

It is started through the `tvswebapp.service`.

---

## Ollama

Ollama is used to run the **LLM model (`llama3.2:1b`) locally**.

The service exposes an HTTP API used by the web application to generate responses.

Default port:

```
127.0.0.1:11434
```

---

## NGINX Reverse Proxy

NGINX is used to control external access to both services.

Configuration example (`tvschat-dev`):

- `/chat` → Node.js Web App
- `/ollama` → Ollama API

Example endpoint:

```
http://localhost:2025/chat
http://localhost:2025/ollama
```

---

# Operation Modes

The system supports **three operating modes**.

## Private Mode

No service is exposed externally.

```
NGINX disabled
```

Both services run internally but cannot be accessed externally.

---

## Production Mode

Only the **web application** is exposed.

```
NGINX → Web App
```

Ollama remains internal and accessible only from the Node.js backend.

---

## Development Mode

Both services are exposed.

```
NGINX → Web App
NGINX → Ollama
```

This mode is useful for debugging and development.

---

# Systemd Integration

The system is controlled through **systemd services**.

## tvschat.socket

Defines the **Unix Domain Socket** used for communication.

```
/run/isel/tvschat/request
```

Permissions:

- User: root  
- Group: tvsgrp  
- Mode: 0660  

This ensures that only authorized users can control the system.

---

## tvschatd.service

Runs the **management daemon** implemented in C.

Responsibilities:

- Accept client requests
- Execute the appropriate management script
- Return results to the client

The daemon is **socket activated**, meaning it only starts when a request arrives.

---

## tvswebapp.service

This service runs the Node.js web application.

Key parameters:

```
NODE_PORT=54321
ExecStart=/usr/bin/node /opt/isel/tvs/tvschat/webapp/tvschat.js
```

---

# Management Scripts

Three Bash scripts are responsible for controlling the environment.

---

## tvschat-run.sh

Starts the services and configures the system mode.

Arguments:

```
tvschat run private
tvschat run prod
tvschat run dev
```

Actions performed:

- Starts `tvswebapp.service`
- Starts `ollama.service`
- Configures NGINX reverse proxy
- Reloads NGINX configuration

---

## tvschat-stop.sh

Stops services and removes external access.

Options:

```
tvschat stop
tvschat stop -llm
```

Actions:

- Removes NGINX proxy configuration
- Stops the web application
- Optionally stops Ollama

---

## tvschat-status.sh

Reports the current state of the system.

Example output:

```
NGINX Mode:   EXPOSTO -> DEV (Chat + Ollama)
Web App:      active
Ollama:       active
```

---

# Daemon Implementation (C)

The daemon (`tvschatd`) is implemented in **C**.

Main responsibilities:

1. Receive socket descriptor from systemd (`sd_listen_fds`)
2. Accept client connections
3. Fork a child process
4. Execute the appropriate management script

Example flow:

```
accept()
   ↓
fork()
   ↓
read command
   ↓
execl(script)
```

Commands supported:

```
run private
run prod
run dev
stop
stop -llm
status
```

The output of the scripts is redirected back to the client.

---

# Client Implementation (C)

The client program (`tvschat`) sends commands to the daemon through the Unix socket.

Example:

```
tvschat run dev
tvschat status
tvschat stop
```

Important features:

- Uses **Unix Domain Sockets**
- Closes stdin (`close(0)`)
- Sends a single request per execution

---

# Installation Script

The script `install-all.sh` automates the deployment process.

Steps performed:

1. Stop previous services
2. Compile C programs
3. Create installation directories
4. Install binaries and scripts
5. Install the web application
6. Configure NGINX
7. Configure systemd services
8. Reload systemd

Installation paths:

```
/opt/isel/tvs/tvschat
/usr/local/bin/tvschat
/etc/systemd/system
```

After installation:

```
tvschat status
```

---

# Security

Access to the management interface is restricted.

Only:

- **root**
- members of **tvsgrp**

can interact with the socket and control the system.

---

# Example Usage

Run in development mode:

```
tvschat run dev
```

Check status:

```
tvschat status
```

Stop services:

```
tvschat stop
```

Stop including Ollama:

```
tvschat stop -llm
```

---

# Conclusion

This project demonstrates how to integrate **system services, reverse proxies, local LLM engines, and Unix socket communication** into a controlled application management system.

The solution provides:

- centralized service management
- flexible deployment modes
- secure local control
- modular architecture
