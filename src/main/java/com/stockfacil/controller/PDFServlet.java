package com.stockfacil.controller;

import com.lowagie.text.Document;
import com.lowagie.text.Element;
import com.lowagie.text.Font;
import com.lowagie.text.FontFactory;
import com.lowagie.text.Image;
import com.lowagie.text.PageSize;
import com.lowagie.text.Paragraph;
import com.lowagie.text.Phrase;
import com.lowagie.text.pdf.PdfPCell;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfWriter;
import com.stockfacil.dao.MovimientoDAO;
import com.stockfacil.dao.ProductoDAO;
import com.stockfacil.model.Movimiento;
import com.stockfacil.model.Producto;
import com.stockfacil.model.Usuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.awt.Color;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;

@WebServlet("/pdf")
/**
 * @author natha
 */
public class PDFServlet extends HttpServlet {

    private static final Color COLOR_PRIMARIO = new Color(0x13, 0x2A, 0x2E);
    private static final Color COLOR_FILA_ALT = new Color(0xF4, 0xF7, 0xF8);

    private final ProductoDAO productoDAO = new ProductoDAO();
    private final MovimientoDAO movimientoDAO = new MovimientoDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession sesion = req.getSession(false);
        Usuario usuario = (sesion != null) ? (Usuario) sesion.getAttribute("usuario") : null;

        if (usuario == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        if (!"ADMIN".equalsIgnoreCase(usuario.getRol())) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Acceso denegado: solo administradores.");
            return;
        }

        String reporte = req.getParameter("reporte");
        LocalDate hoy = LocalDate.now();

        try (ByteArrayOutputStream baos = new ByteArrayOutputStream()) {
            Document doc = new Document(PageSize.LETTER, 36, 36, 36, 36);
            PdfWriter.getInstance(doc, baos);
            doc.open();

            String tituloReporte;
            String subtitulo = "Generado el: " + hoy;
            String nombreArchivo;

            if ("movimientos".equals(reporte)) {
                LocalDate desde = ReporteServlet.leerFecha(req.getParameter("desde"), hoy.withDayOfMonth(1));
                LocalDate hasta = ReporteServlet.leerFecha(req.getParameter("hasta"), hoy);

                tituloReporte = "Reporte de Movimientos por Fecha";
                subtitulo = "Rango: " + desde + " al " + hasta + "  |  Generado el: " + hoy;
                nombreArchivo = "movimientos_" + desde + "_a_" + hasta + ".pdf";

                agregarEncabezado(doc, tituloReporte, subtitulo);

                List<Movimiento> lista = movimientoDAO.listarPorFecha(desde, hasta);
                PdfPTable tabla = crearTabla(
                        new float[]{1.4f, 2.2f, 1.1f, 1.0f, 1.8f},
                        new int[]{Element.ALIGN_LEFT, Element.ALIGN_LEFT, Element.ALIGN_CENTER, Element.ALIGN_RIGHT, Element.ALIGN_LEFT},
                        "Fecha", "Producto", "Tipo", "Cantidad", "Usuario"
                );

                for (Movimiento m : lista) {
                    agregarFila(tabla,
                            m.getFechaTexto(),
                            nvl(m.getNombreProducto()),
                            nvl(m.getTipo()),
                            String.valueOf(m.getCantidad()),
                            nvl(m.getNombreUsuario())
                    );
                }
                if (lista.isEmpty()) {
                    agregarFilaVacia(tabla, 5, "Sin movimientos en esas fechas.");
                }
                doc.add(tabla);

            } else {
                tituloReporte = "Reporte de Productos con Stock Bajo";
                nombreArchivo = "stock_bajo_" + hoy + ".pdf";

                agregarEncabezado(doc, tituloReporte, subtitulo);

                List<Producto> lista = productoDAO.listarStockBajo();
                PdfPTable tabla = crearTabla(
                        new float[]{1.2f, 2.5f, 1.8f, 0.9f, 0.9f},
                        new int[]{Element.ALIGN_LEFT, Element.ALIGN_LEFT, Element.ALIGN_LEFT, Element.ALIGN_RIGHT, Element.ALIGN_RIGHT},
                        "Código", "Producto", "Categoría", "Stock", "Mínimo"
                );

                for (Producto p : lista) {
                    agregarFila(tabla,
                            nvl(p.getCodigo()),
                            nvl(p.getNombre()),
                            nvl(p.getNombreCategoria()),
                            String.valueOf(p.getStock()),
                            String.valueOf(p.getStockMinimo())
                    );
                }
                if (lista.isEmpty()) {
                    agregarFilaVacia(tabla, 5, "Ningún producto en stock bajo.");
                }
                doc.add(tabla);
            }

            doc.close();

            resp.setContentType("application/pdf");
            resp.setHeader("Content-Disposition", "attachment; filename=\"" + nombreArchivo + "\"");
            resp.setContentLength(baos.size());
            baos.writeTo(resp.getOutputStream());
            resp.getOutputStream().flush();

        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    private void agregarEncabezado(Document doc, String tituloReporte, String subtitulo) {
        PdfPTable header = new PdfPTable(new float[]{1f, 4f});
        header.setWidthPercentage(100);
        header.setSpacingAfter(14f);

        PdfPCell logoCell = new PdfPCell();
        logoCell.setBorder(PdfPCell.NO_BORDER);
        logoCell.setVerticalAlignment(Element.ALIGN_MIDDLE);

        String rutaLogo = getServletContext().getRealPath("/img/IconoSF.png");
        if (rutaLogo != null) {
            try {
                Image logo = Image.getInstance(rutaLogo);
                logo.scaleToFit(56, 56);
                logoCell.addElement(logo);
            } catch (Exception ignored) {
                // Si no se carga el logo, el PDF sigue generándose sin fallar
            }
        }
        header.addCell(logoCell);

        Font fNegocio = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 16, COLOR_PRIMARIO);
        Font fTitulo = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12, Color.DARK_GRAY);
        Font fMeta = FontFactory.getFont(FontFactory.HELVETICA, 9.5f, Color.GRAY);

        PdfPCell infoCell = new PdfPCell();
        infoCell.setBorder(PdfPCell.NO_BORDER);
        infoCell.setVerticalAlignment(Element.ALIGN_MIDDLE);
        infoCell.addElement(new Paragraph("StockFácil", fNegocio));
        infoCell.addElement(new Paragraph(tituloReporte, fTitulo));
        infoCell.addElement(new Paragraph(subtitulo, fMeta));
        header.addCell(infoCell);

        doc.add(header);
    }

    private PdfPTable crearTabla(float[] anchos, int[] alineaciones, String... columnas) {
        PdfPTable tabla = new PdfPTable(anchos);
        tabla.setWidthPercentage(100);
        tabla.setHeaderRows(1);

        Font fHeader = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 9.5f, Color.WHITE);
        for (int i = 0; i < columnas.length; i++) {
            PdfPCell celda = new PdfPCell(new Phrase(columnas[i], fHeader));
            celda.setBackgroundColor(COLOR_PRIMARIO);
            celda.setHorizontalAlignment(alineaciones[i]);
            celda.setPadding(6f);
            tabla.addCell(celda);
        }
        return tabla;
    }

    private void agregarFila(PdfPTable tabla, String... valores) {
        int filaActual = tabla.getRows().size();
        Color bg = (filaActual % 2 == 0) ? COLOR_FILA_ALT : Color.WHITE;
        Font fTexto = FontFactory.getFont(FontFactory.HELVETICA, 9f, Color.BLACK);

        int cols = tabla.getNumberOfColumns();
        PdfPCell[] headers = tabla.getRow(0).getCells();

        for (int i = 0; i < cols; i++) {
            String texto = (i < valores.length) ? valores[i] : "";
            PdfPCell celda = new PdfPCell(new Phrase(texto, fTexto));
            celda.setBackgroundColor(bg);
            celda.setHorizontalAlignment(headers[i].getHorizontalAlignment());
            celda.setPadding(5f);
            tabla.addCell(celda);
        }
    }

    private void agregarFilaVacia(PdfPTable tabla, int colspan, String mensaje) {
        Font fVacio = FontFactory.getFont(FontFactory.HELVETICA_OBLIQUE, 9.5f, Color.GRAY);
        PdfPCell celda = new PdfPCell(new Phrase(mensaje, fVacio));
        celda.setColspan(colspan);
        celda.setPadding(10f);
        celda.setHorizontalAlignment(Element.ALIGN_CENTER);
        tabla.addCell(celda);
    }

    private String nvl(String s) {
        return s == null ? "" : s;
    }
}