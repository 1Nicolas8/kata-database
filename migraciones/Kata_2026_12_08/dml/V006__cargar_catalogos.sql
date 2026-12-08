INSERT INTO roles (id_rol, nombre) VALUES
    (1, 'Administrador'),
    (2, 'Candidato');

INSERT INTO estados_asignacion (id_estado, nombre) VALUES
    (1, 'Pendiente'),
    (2, 'En curso'),
    (3, 'Finalizada');

INSERT INTO estados_envio (id_estado, nombre) VALUES
    (1, 'Calificado'),
    (2, 'Error de compilación'),
    (3, 'Tiempo excedido'),
    (4, 'Memoria excedida');

INSERT INTO lenguajes (id_lenguaje, nombre, version, plantilla) VALUES
(1, 'Java', '21', $plantilla$import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);

    }
}
$plantilla$),
(2, 'JavaScript (Node.js)', '24', $plantilla$const entrada = require('fs').readFileSync(0, 'utf8');

$plantilla$),
(3, 'Python', '3.13', $plantilla$import sys

entrada = sys.stdin.read()

$plantilla$);
