<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="br.com.painel.servlet.AppointmentServlet" %>
<!DOCTYPE html>
<html lang="pt-BR">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Painel de Avisos e Agendamentos</title>
    <link rel="stylesheet" href="styles.css" />
  </head>
  <body>
    <div class="page">
      <header class="page__header">
        <div class="brand">
          <div class="brand__icon">A</div>
          <div>
            <p class="eyebrow">Agendai</p>
            <h1>Quadro de avisos inteligente</h1>
            <p class="subtitle">
              Cadastre atendimentos, publique avisos e acompanhe o fluxo com quadros interativos.
            </p>
          </div>
        </div>
        <div class="header-actions">
          <span class="chip">A carga de trabalho hoje está leve.</span>
          <button type="button" class="ghost">Relatório PDF</button>
          <button type="button" class="ghost">Personalizar</button>
        </div>
      </header>

      <%
        List<AppointmentServlet.Appointment> appointments =
            (List<AppointmentServlet.Appointment>) request.getAttribute("appointments");
        if (appointments == null) {
          appointments = new ArrayList<>();
        }
        List<AppointmentServlet.Notice> notices =
            (List<AppointmentServlet.Notice>) request.getAttribute("notices");
        if (notices == null) {
          notices = new ArrayList<>();
        }

        List<AppointmentServlet.Appointment> waiting = new ArrayList<>();
        List<AppointmentServlet.Appointment> inProgress = new ArrayList<>();
        List<AppointmentServlet.Appointment> done = new ArrayList<>();

        for (AppointmentServlet.Appointment appointment : appointments) {
          if ("aguardando".equals(appointment.getStatus())) {
            waiting.add(appointment);
          } else if ("em-atendimento".equals(appointment.getStatus())) {
            inProgress.add(appointment);
          } else {
            done.add(appointment);
          }
        }
      %>

      <section class="stats">
        <div class="stat-card">
          <p>Total</p>
          <h3><%= appointments.size() %></h3>
        </div>
        <div class="stat-card aguardando">
          <p>Aguardando</p>
          <h3><%= waiting.size() %></h3>
        </div>
        <div class="stat-card em-atendimento">
          <p>Em curso</p>
          <h3><%= inProgress.size() %></h3>
        </div>
        <div class="stat-card atendido">
          <p>Finalizados</p>
          <h3><%= done.size() %></h3>
        </div>
      </section>

      <main class="content">
        <section class="card">
          <h2>Novo agendamento</h2>
          <form action="appointments" method="post" class="form form--grid">
            <label>
              Data e hora agendada
              <input type="datetime-local" name="scheduledAt" required />
            </label>

            <label>
              Local de atendimento
              <input type="text" name="location" placeholder="Ex: Sala 03" required />
            </label>

            <label>
              Tipo de atividade
              <input
                type="text"
                name="activityType"
                placeholder="Ex: Instalação de equipamento"
                required
              />
            </label>

            <label>
              Nome do técnico
              <input
                type="text"
                name="technicianName"
                placeholder="Ex: Ana Pereira"
                required
              />
            </label>

            <label>
              Solicitante
              <input
                type="text"
                name="requesterName"
                placeholder="Nome de quem solicitou"
                required
              />
            </label>

            <label>
              Status
              <select name="status" required>
                <option value="">Selecione</option>
                <option value="aguardando">Aguardando atendimento</option>
                <option value="em-atendimento">Em atendimento</option>
                <option value="atendido">Atendido</option>
              </select>
            </label>

            <label class="full">
              Observações
              <textarea name="notes" rows="3" placeholder="Informações adicionais."></textarea>
            </label>

            <button type="submit" class="full">Cadastrar atendimento</button>
          </form>
          <% String message = (String) request.getAttribute("message"); %>
          <% if (message != null) { %>
            <p class="form__feedback"><%= message %></p>
          <% } %>
        </section>

        <section class="card">
          <h2>Publicar aviso</h2>
          <form action="appointments" method="post" class="form">
            <input type="hidden" name="action" value="notice" />
            <label>
              Título do aviso
              <input type="text" name="noticeTitle" placeholder="Ex: Reunião geral" required />
            </label>
            <label>
              Conteúdo
              <textarea name="noticeContent" rows="4" placeholder="Descreva o comunicado..." required></textarea>
            </label>
            <label>
              Prioridade
              <select name="noticePriority" required>
                <option value="baixa">Baixa</option>
                <option value="media">Média</option>
                <option value="alta">Alta</option>
              </select>
            </label>
            <button type="submit">Postar aviso</button>
          </form>
        </section>
      </main>

      <section class="boards">
        <div class="board aguardando">
          <div class="board__header">
            <h3>Aguardando atendimento</h3>
            <span><%= waiting.size() %></span>
          </div>
          <div class="board__body">
            <% if (waiting.isEmpty()) { %>
              <div class="empty-state">Nenhum registro</div>
            <% } else { %>
              <% for (AppointmentServlet.Appointment appointment : waiting) { %>
                <article class="appointment">
                  <div class="appointment__header">
                    <strong><%= appointment.getActivityType() %></strong>
                    <span class="appointment__status aguardando">Aguardando</span>
                  </div>
                  <div class="appointment__info">
                    <div><strong>Data:</strong> <%= appointment.getScheduledAtFormatted() %></div>
                    <div><strong>Local:</strong> <%= appointment.getLocation() %></div>
                    <div><strong>Técnico:</strong> <%= appointment.getTechnicianName() %></div>
                    <div><strong>Solicitante:</strong> <%= appointment.getRequesterName() %></div>
                  </div>
                  <% if (appointment.getNotes() != null) { %>
                    <p class="appointment__notes"><%= appointment.getNotes() %></p>
                  <% } %>
                  <form action="appointments" method="post" class="inline-form">
                    <input type="hidden" name="action" value="move" />
                    <input type="hidden" name="appointmentId" value="<%= appointment.getId() %>" />
                    <input type="hidden" name="nextStatus" value="<%= appointment.getNextStatus() %>" />
                    <button type="submit" class="ghost"><%= appointment.getNextStatusLabel() %></button>
                  </form>
                </article>
              <% } %>
            <% } %>
          </div>
        </div>

        <div class="board em-atendimento">
          <div class="board__header">
            <h3>Em atendimento</h3>
            <span><%= inProgress.size() %></span>
          </div>
          <div class="board__body">
            <% if (inProgress.isEmpty()) { %>
              <div class="empty-state">Nenhum registro</div>
            <% } else { %>
              <% for (AppointmentServlet.Appointment appointment : inProgress) { %>
                <article class="appointment">
                  <div class="appointment__header">
                    <strong><%= appointment.getActivityType() %></strong>
                    <span class="appointment__status em-atendimento">Em atendimento</span>
                  </div>
                  <div class="appointment__info">
                    <div><strong>Data:</strong> <%= appointment.getScheduledAtFormatted() %></div>
                    <div><strong>Local:</strong> <%= appointment.getLocation() %></div>
                    <div><strong>Técnico:</strong> <%= appointment.getTechnicianName() %></div>
                    <div><strong>Solicitante:</strong> <%= appointment.getRequesterName() %></div>
                  </div>
                  <% if (appointment.getNotes() != null) { %>
                    <p class="appointment__notes"><%= appointment.getNotes() %></p>
                  <% } %>
                  <form action="appointments" method="post" class="inline-form">
                    <input type="hidden" name="action" value="move" />
                    <input type="hidden" name="appointmentId" value="<%= appointment.getId() %>" />
                    <input type="hidden" name="nextStatus" value="<%= appointment.getNextStatus() %>" />
                    <button type="submit" class="ghost"><%= appointment.getNextStatusLabel() %></button>
                  </form>
                </article>
              <% } %>
            <% } %>
          </div>
        </div>

        <div class="board atendido">
          <div class="board__header">
            <h3>Atendido</h3>
            <span><%= done.size() %></span>
          </div>
          <div class="board__body">
            <% if (done.isEmpty()) { %>
              <div class="empty-state">Nenhum registro</div>
            <% } else { %>
              <% for (AppointmentServlet.Appointment appointment : done) { %>
                <article class="appointment">
                  <div class="appointment__header">
                    <strong><%= appointment.getActivityType() %></strong>
                    <span class="appointment__status atendido">Atendido</span>
                  </div>
                  <div class="appointment__info">
                    <div><strong>Data:</strong> <%= appointment.getScheduledAtFormatted() %></div>
                    <div><strong>Local:</strong> <%= appointment.getLocation() %></div>
                    <div><strong>Técnico:</strong> <%= appointment.getTechnicianName() %></div>
                    <div><strong>Solicitante:</strong> <%= appointment.getRequesterName() %></div>
                  </div>
                  <% if (appointment.getNotes() != null) { %>
                    <p class="appointment__notes"><%= appointment.getNotes() %></p>
                  <% } %>
                </article>
              <% } %>
            <% } %>
          </div>
        </div>

        <div class="board board--notice">
          <div class="board__header">
            <h3>Quadro de avisos</h3>
            <span><%= notices.size() %></span>
          </div>
          <div class="board__body">
            <% if (notices.isEmpty()) { %>
              <div class="empty-state">Nenhum aviso publicado</div>
            <% } else { %>
              <% for (AppointmentServlet.Notice notice : notices) { %>
                <article class="notice <%= notice.getPriority() %>">
                  <div class="notice__header">
                    <strong><%= notice.getTitle() %></strong>
                    <span><%= notice.getCreatedAtFormatted() %></span>
                  </div>
                  <p><%= notice.getContent() %></p>
                </article>
              <% } %>
            <% } %>
          </div>
        </div>
      </section>
    </div>
  </body>
</html>
