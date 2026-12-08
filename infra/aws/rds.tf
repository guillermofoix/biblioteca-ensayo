# Parte 2: la base de datos. Terraform lee TODOS los .tf de la carpeta: este fichero se suma a main.tf

# Contraseña aleatoria (provider "random": Terraform lo descarga solo en el próximo init)
resource "random_password" "bd" {
  length  = 24
  special = false
}

# Cortafuegos de la base de datos: PostgreSQL solo desde las máquinas con el security group de producción
resource "aws_security_group" "bd" {
  name        = "aula-db-terraform-sg"
  description = "PostgreSQL solo desde la EC2 de produccion"

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [data.aws_security_group.produccion.id]
  }
}

resource "aws_db_instance" "biblioteca" {
  identifier             = "aula-db-terraform"
  engine                 = "postgres"
  engine_version         = "18"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  storage_type           = "gp3"
  db_name                = "biblioteca"
  username               = "postgres"
  password               = random_password.bd.result
  vpc_security_group_ids = [aws_security_group.bd.id]
  publicly_accessible    = false
  backup_retention_period = 7
  apply_immediately      = true

  # En el laboratorio: se puede borrar sin más. En una empresa: deletion_protection = true y una instantánea final
  skip_final_snapshot = true
}

output "database_url" {
  value = format("postgresql://postgres:%s@%s:5432/biblioteca?sslmode=require",
    random_password.bd.result, aws_db_instance.biblioteca.address)
  sensitive = true
}
