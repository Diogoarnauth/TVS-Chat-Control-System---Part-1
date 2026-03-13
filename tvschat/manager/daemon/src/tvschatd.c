#include <unistd.h>
#include <stdio.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <systemd/sd-daemon.h>

#define BASE_PATH "/opt/isel/tvs/tvschat/manager/daemon/bin"

int main()
{
	int n = sd_listen_fds(0);

    if (n < 0) {
        perror("Erro ao receber descritores do systemd");
        exit(1);
    }
    if (n != 1) {
        fprintf(stderr, "Erro: Esperava exatamente 1 socket, recebi %d.\n", n);
        exit(1);
    }

    // 2. Definir o FD
    // A macro SD_LISTEN_FDS_START é definida na biblioteca (vale 3)
    int server_fd = SD_LISTEN_FDS_START;
	while (1)
	{
		int client_fd = accept(server_fd, NULL, NULL);

		if (client_fd < 0)
		{
			perror("Accept falhou");
			continue;
		}

		pid_t pid = fork();

		if (pid == 0)
		{
			char buffer[256] = {0};
			read(client_fd, buffer, 255);

			// Redirecionar output para o cliente
			dup2(client_fd, STDOUT_FILENO);
			dup2(client_fd, STDERR_FILENO);
			close(client_fd); 

			//STATUS
			if (strncmp(buffer, "status", 6) == 0)
			{
				execl(BASE_PATH "/tvschat-status.sh", "tvschat-status.sh", NULL);
			}

			//STOP
			else if (strncmp(buffer, "stop", 4) == 0)
			{
				// se tem flag -llm
				if (strstr(buffer, "-llm"))
				{
					execl(BASE_PATH "/tvschat-stop.sh", "tvschat-stop.sh", "-llm", NULL);
				}
				else
				{
					execl(BASE_PATH "/tvschat-stop.sh", "tvschat-stop.sh", NULL);
				}
			}

			// RUN (private | prod | dev)
			else if (strncmp(buffer, "run", 3) == 0)
			{
				char *mode = "private";
				if (strstr(buffer, "dev"))
					mode = "dev";
				else if (strstr(buffer, "prod"))
					mode = "prod";

				execl(BASE_PATH "/tvschat-run.sh", "tvschat-run.sh", mode, NULL);
			}

			printf("Erro: Comando desconhecido ou script não encontrado: %s\n", buffer);
			exit(1);
		}

		close(client_fd); 

		waitpid(-1, NULL, WNOHANG);
	}
}
