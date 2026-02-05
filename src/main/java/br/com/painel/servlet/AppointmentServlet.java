package br.com.painel.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class AppointmentServlet extends HttpServlet {
    private static final DateTimeFormatter INPUT_FORMAT = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm");
    private static final DateTimeFormatter OUTPUT_FORMAT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    private String jdbcUrl;
    private String jdbcUser;
    private String jdbcPassword;

    @Override
    public void init() throws ServletException {
        jdbcUrl = getServletContext().getInitParameter("JDBC_URL");
        jdbcUser = getServletContext().getInitParameter("JDBC_USER");
        jdbcPassword = getServletContext().getInitParameter("JDBC_PASSWORD");

        if (jdbcUrl == null || jdbcUser == null) {
            throw new ServletException("Configuração JDBC ausente.");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Appointment> appointments = new ArrayList<>();
        List<Notice> notices = new ArrayList<>();

        try (Connection connection = getConnection();
             PreparedStatement statement = connection.prepareStatement(
                     "SELECT id, scheduled_at, location, activity_type, technician_name, requester_name, notes, "
                             + "status, created_at FROM appointments ORDER BY created_at DESC")) {
            ResultSet resultSet = statement.executeQuery();
            while (resultSet.next()) {
                appointments.add(new Appointment(
                        resultSet.getInt("id"),
                        resultSet.getTimestamp("scheduled_at").toLocalDateTime(),
                        resultSet.getString("location"),
                        resultSet.getString("activity_type"),
                        resultSet.getString("technician_name"),
                        resultSet.getString("requester_name"),
                        resultSet.getString("notes"),
                        resultSet.getString("status"),
                        resultSet.getTimestamp("created_at").toLocalDateTime()
                ));
            }
        } catch (SQLException ex) {
            throw new ServletException("Erro ao buscar atendimentos.", ex);
        }

        try (Connection connection = getConnection();
             PreparedStatement statement = connection.prepareStatement(
                     "SELECT id, title, content, priority, created_at FROM notices ORDER BY created_at DESC")) {
            ResultSet resultSet = statement.executeQuery();
            while (resultSet.next()) {
                notices.add(new Notice(
                        resultSet.getInt("id"),
                        resultSet.getString("title"),
                        resultSet.getString("content"),
                        resultSet.getString("priority"),
                        resultSet.getTimestamp("created_at").toLocalDateTime()
                ));
            }
        } catch (SQLException ex) {
            throw new ServletException("Erro ao buscar avisos.", ex);
        }

        request.setAttribute("appointments", appointments);
        request.setAttribute("notices", notices);
        RequestDispatcher dispatcher = request.getRequestDispatcher("/index.jsp");
        dispatcher.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("move".equals(action)) {
            moveAppointment(request, response);
            return;
        }
        if ("notice".equals(action)) {
            createNotice(request, response);
            return;
        }

        String scheduledAt = request.getParameter("scheduledAt");
        String location = request.getParameter("location");
        String activityType = request.getParameter("activityType");
        String technicianName = request.getParameter("technicianName");
        String requesterName = request.getParameter("requesterName");
        String notes = request.getParameter("notes");
        String status = request.getParameter("status");

        if (isEmpty(scheduledAt) || isEmpty(location) || isEmpty(activityType)
                || isEmpty(technicianName) || isEmpty(requesterName) || isEmpty(status)) {
            request.setAttribute("message", "Preencha todos os campos obrigatórios.");
            doGet(request, response);
            return;
        }

        LocalDateTime scheduledDateTime = LocalDateTime.parse(scheduledAt, INPUT_FORMAT);
        LocalDateTime createdAt = LocalDateTime.now(ZoneId.of("America/Sao_Paulo"));

        try (Connection connection = getConnection();
             PreparedStatement statement = connection.prepareStatement(
                     "INSERT INTO appointments (scheduled_at, location, activity_type, technician_name, requester_name, "
                             + "notes, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)")) {
            statement.setTimestamp(1, Timestamp.valueOf(scheduledDateTime));
            statement.setString(2, location);
            statement.setString(3, activityType);
            statement.setString(4, technicianName);
            statement.setString(5, requesterName);
            statement.setString(6, isEmpty(notes) ? null : notes);
            statement.setString(7, status);
            statement.setTimestamp(8, Timestamp.valueOf(createdAt));
            statement.executeUpdate();
        } catch (SQLException ex) {
            throw new ServletException("Erro ao salvar atendimento.", ex);
        }

        request.setAttribute("message", "Atendimento cadastrado com sucesso!");
        doGet(request, response);
    }

    private Connection getConnection() throws SQLException {
        return DriverManager.getConnection(jdbcUrl, jdbcUser, jdbcPassword);
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }

    private void moveAppointment(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String id = request.getParameter("appointmentId");
        String nextStatus = request.getParameter("nextStatus");

        if (isEmpty(id) || isEmpty(nextStatus)) {
            request.setAttribute("message", "Não foi possível mover o atendimento.");
            doGet(request, response);
            return;
        }

        try (Connection connection = getConnection();
             PreparedStatement statement = connection.prepareStatement(
                     "UPDATE appointments SET status = ? WHERE id = ?")) {
            statement.setString(1, nextStatus);
            statement.setInt(2, Integer.parseInt(id));
            statement.executeUpdate();
        } catch (SQLException ex) {
            throw new ServletException("Erro ao mover atendimento.", ex);
        }

        request.setAttribute("message", "Atendimento movido com sucesso!");
        doGet(request, response);
    }

    private void createNotice(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String title = request.getParameter("noticeTitle");
        String content = request.getParameter("noticeContent");
        String priority = request.getParameter("noticePriority");

        if (isEmpty(title) || isEmpty(content) || isEmpty(priority)) {
            request.setAttribute("message", "Preencha todos os campos do aviso.");
            doGet(request, response);
            return;
        }

        LocalDateTime createdAt = LocalDateTime.now(ZoneId.of("America/Sao_Paulo"));

        try (Connection connection = getConnection();
             PreparedStatement statement = connection.prepareStatement(
                     "INSERT INTO notices (title, content, priority, created_at) VALUES (?, ?, ?, ?)")) {
            statement.setString(1, title);
            statement.setString(2, content);
            statement.setString(3, priority);
            statement.setTimestamp(4, Timestamp.valueOf(createdAt));
            statement.executeUpdate();
        } catch (SQLException ex) {
            throw new ServletException("Erro ao salvar aviso.", ex);
        }

        request.setAttribute("message", "Aviso publicado com sucesso!");
        doGet(request, response);
    }

    public static class Appointment {
        private final int id;
        private final LocalDateTime scheduledAt;
        private final String location;
        private final String activityType;
        private final String technicianName;
        private final String requesterName;
        private final String notes;
        private final String status;
        private final LocalDateTime createdAt;

        public Appointment(int id, LocalDateTime scheduledAt, String location, String activityType,
                           String technicianName, String requesterName, String notes, String status,
                           LocalDateTime createdAt) {
            this.id = id;
            this.scheduledAt = scheduledAt;
            this.location = location;
            this.activityType = activityType;
            this.technicianName = technicianName;
            this.requesterName = requesterName;
            this.notes = notes;
            this.status = status;
            this.createdAt = createdAt;
        }

        public int getId() {
            return id;
        }

        public String getScheduledAtFormatted() {
            return scheduledAt.format(OUTPUT_FORMAT);
        }

        public String getLocation() {
            return location;
        }

        public String getActivityType() {
            return activityType;
        }

        public String getTechnicianName() {
            return technicianName;
        }

        public String getRequesterName() {
            return requesterName;
        }

        public String getNotes() {
            return notes;
        }

        public String getStatus() {
            return status;
        }

        public String getStatusLabel() {
            switch (status) {
                case "aguardando":
                    return "Aguardando atendimento";
                case "em-atendimento":
                    return "Em atendimento";
                case "atendido":
                    return "Atendido";
                default:
                    return status;
            }
        }

        public String getCreatedAtFormatted() {
            return createdAt.format(OUTPUT_FORMAT);
        }

        public String getNextStatus() {
            switch (status) {
                case "aguardando":
                    return "em-atendimento";
                case "em-atendimento":
                    return "atendido";
                default:
                    return "atendido";
            }
        }

        public String getNextStatusLabel() {
            switch (status) {
                case "aguardando":
                    return "Mover para Em Atendimento";
                case "em-atendimento":
                    return "Mover para Atendido";
                default:
                    return "Atendido";
            }
        }
    }

    public static class Notice {
        private final int id;
        private final String title;
        private final String content;
        private final String priority;
        private final LocalDateTime createdAt;

        public Notice(int id, String title, String content, String priority, LocalDateTime createdAt) {
            this.id = id;
            this.title = title;
            this.content = content;
            this.priority = priority;
            this.createdAt = createdAt;
        }

        public int getId() {
            return id;
        }

        public String getTitle() {
            return title;
        }

        public String getContent() {
            return content;
        }

        public String getPriority() {
            return priority;
        }

        public String getCreatedAtFormatted() {
            return createdAt.format(OUTPUT_FORMAT);
        }
    }
}
