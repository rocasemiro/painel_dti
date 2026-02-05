# Painel de Avisos e Agendamentos (Apache + Tomcat + MySQL)

Aplicação web baseada em Apache HTTPD como proxy, Apache Tomcat para servir o app Java (Servlet/JSP) e MySQL como base de dados.

## Estrutura

- `webapp/`: arquivos JSP/CSS e `WEB-INF/web.xml` para o Tomcat.
- `src/main/java/`: servlet responsável por listar/cadastrar atendimentos e avisos.
- `sql/`: script de criação do banco e tabela.
- `config/apache/`: exemplo de VirtualHost do Apache.

## Banco de dados (MySQL)

1. Crie o banco e a tabela:

```sql
SOURCE sql/schema.sql;
```

2. Crie um usuário (exemplo):

```sql
CREATE USER 'painel_user'@'localhost' IDENTIFIED BY 'painel_pass';
GRANT ALL PRIVILEGES ON painel_agendamentos.* TO 'painel_user'@'localhost';
FLUSH PRIVILEGES;
```

## Tomcat

1. Copie o conteúdo de `webapp/` para `TOMCAT_HOME/webapps/painel-agendamentos/`.
2. Compile o servlet e coloque o `.class` em `TOMCAT_HOME/webapps/painel-agendamentos/WEB-INF/classes/`.
3. Adicione o driver MySQL no classpath do Tomcat (por exemplo, `mysql-connector-j.jar` em `TOMCAT_HOME/lib`).
4. Configure os parâmetros JDBC no `web.xml` (context params):

```xml
<context-param>
  <param-name>JDBC_URL</param-name>
  <param-value>jdbc:mysql://localhost:3306/painel_agendamentos?useSSL=false&serverTimezone=America/Sao_Paulo</param-value>
</context-param>
<context-param>
  <param-name>JDBC_USER</param-name>
  <param-value>painel_user</param-value>
</context-param>
<context-param>
  <param-name>JDBC_PASSWORD</param-name>
  <param-value>painel_pass</param-value>
</context-param>
```

5. Inicie o Tomcat e acesse: `http://localhost:8080/painel-agendamentos/`.

## Apache HTTPD

1. Habilite os módulos `proxy` e `proxy_http`.
2. Copie o arquivo `config/apache/painel-agendamentos.conf` para o diretório de sites disponíveis.
3. Habilite o site e reinicie o Apache.

## Observações

- Status disponíveis: `aguardando`, `em-atendimento`, `atendido`.
- Campos adicionais de atendimento: solicitante e observações.
- Avisos possuem prioridade `baixa`, `media` ou `alta`.
- O servlet usa o timezone `America/Sao_Paulo` para o horário de criação.
