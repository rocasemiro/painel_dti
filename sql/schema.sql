CREATE DATABASE IF NOT EXISTS painel_agendamentos CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE painel_agendamentos;

CREATE TABLE IF NOT EXISTS appointments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  scheduled_at DATETIME NOT NULL,
  location VARCHAR(120) NOT NULL,
  activity_type VARCHAR(160) NOT NULL,
  technician_name VARCHAR(120) NOT NULL,
  requester_name VARCHAR(120) NOT NULL,
  notes TEXT,
  status ENUM('aguardando', 'em-atendimento', 'atendido') NOT NULL,
  created_at DATETIME NOT NULL
);

CREATE TABLE IF NOT EXISTS notices (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(160) NOT NULL,
  content TEXT NOT NULL,
  priority ENUM('baixa', 'media', 'alta') NOT NULL,
  created_at DATETIME NOT NULL
);
