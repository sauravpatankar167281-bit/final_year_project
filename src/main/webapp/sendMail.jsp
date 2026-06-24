<%@ page import="jakarta.mail.*, jakarta.mail.internet.*, java.util.Properties" %>
<%!
    public static void sendEmail(String to, String subject, String body) {
        final String from = "sauravpatankar167281@gmail.com";
        final String appPassword = "qvkp uxsl wvia ngxj";

        Properties props = new Properties();
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.ssl.trust", "smtp.gmail.com");

        Session session = Session.getInstance(props, new jakarta.mail.Authenticator() {
            protected jakarta.mail.PasswordAuthentication getPasswordAuthentication() {
                return new jakarta.mail.PasswordAuthentication(from, appPassword);
            }
        });
        session.setDebug(true);   // DEBUG – prints SMTP details to console

        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(from));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(to));
            message.setSubject(subject);
            message.setContent(body, "text/html; charset=utf-8");
            Transport.send(message);
            System.out.println("Email sent successfully to " + to);   // DEBUG
        } catch (MessagingException e) {
            e.printStackTrace();   // DEBUG – prints stack trace to console
            System.out.println("Email sending failed: " + e.getMessage());   // DEBUG
        }
    }
%>