#include <unistd.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <fcntl.h>

#define SOCKET_PATH "/run/isel/tvschat/request"

int main(int argc, const char * argv[]) {

close(0); 
open("/dev/null", O_RDONLY); // n recebe nada pelo teclado

if (argc < 2) return 1;

int client_fd = socket(AF_UNIX, SOCK_STREAM, 0); // cria unix socket tipo stream

    if (client_fd == -1) {
        perror("Erro ao criar socket");
        exit(1);
    }

struct sockaddr_un addr;

    memset(&addr, 0, sizeof(addr));
    addr.sun_family = AF_UNIX;
    strncpy(addr.sun_path, SOCKET_PATH, sizeof(addr.sun_path) - 1);

    if (connect(client_fd, (struct sockaddr*)&addr, sizeof(addr)) == -1) {
        perror("Erro ao conectar ao daemon");
        exit(1);
    }

    char buffer[256];
    memset(buffer, 0, 256);

    for (int i = 1; i < argc; i++) {
        strcat(buffer, argv[i]);
        if (i < argc - 1) strcat(buffer, " "); 
    }

    write(client_fd, buffer, strlen(buffer));

    char resposta[1024];                
    int n = read(client_fd, resposta, 1023); 
    
    if (n > 0) {
        write(1, resposta, n);          
    }
    
    close(client_fd);
    return 0;
}