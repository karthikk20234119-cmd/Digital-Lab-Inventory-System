const ExcelJS = require('exceljs');
const PDFDocument = require('pdfkit');
const createCsvWriter = require('csv-writer').createObjectCsvWriter;

// Export to CSV
exports.exportToCSV = async (data, headers, filename) => {
  const csvWriter = createCsvWriter({
    path: filename,
    header: headers
  });

  await csvWriter.writeRecords(data);
  return filename;
};

// Export to Excel
exports.exportToExcel = async (data, headers, filename, sheetName = 'Sheet1') => {
  const workbook = new ExcelJS.Workbook();
  const worksheet = workbook.addWorksheet(sheetName);

  // Add headers
  worksheet.columns = headers.map(header => ({
    header: header.header,
    key: header.key,
    width: header.width || 15
  }));

  // Style header row
  worksheet.getRow(1).font = { bold: true };
  worksheet.getRow(1).fill = {
    type: 'pattern',
    pattern: 'solid',
    fgColor: { argb: 'FFE0E0E0' }
  };

  // Add data
  data.forEach(row => {
    worksheet.addRow(row);
  });

  // Auto-fit columns
  worksheet.columns.forEach(column => {
    let maxLength = 0;
    column.eachCell({ includeEmpty: true }, cell => {
      const columnLength = cell.value ? cell.value.toString().length : 10;
      if (columnLength > maxLength) {
        maxLength = columnLength;
      }
    });
    column.width = maxLength < 10 ? 10 : maxLength + 2;
  });

  await workbook.xlsx.writeFile(filename);
  return filename;
};

// Export to PDF
exports.exportToPDF = async (data, headers, filename, title = 'Report') => {
  return new Promise((resolve, reject) => {
    const doc = new PDFDocument();
    const stream = require('fs').createWriteStream(filename);
    
    doc.pipe(stream);

    // Add title
    doc.fontSize(20).text(title, { align: 'center' });
    doc.moveDown();

    // Add date
    doc.fontSize(10).text(`Generated on: ${new Date().toLocaleString()}`, { align: 'center' });
    doc.moveDown(2);

    // Add table
    let yPosition = doc.y;
    const rowHeight = 20;
    const colWidth = (doc.page.width - 100) / headers.length;

    // Header row
    headers.forEach((header, i) => {
      doc.rect(50 + i * colWidth, yPosition, colWidth, rowHeight)
         .stroke();
      doc.fontSize(10)
         .font('Helvetica-Bold')
         .text(header.header, 55 + i * colWidth, yPosition + 5, {
           width: colWidth - 10,
           align: 'left'
         });
    });

    yPosition += rowHeight;

    // Data rows
    data.forEach((row, rowIndex) => {
      if (yPosition + rowHeight > doc.page.height - 50) {
        doc.addPage();
        yPosition = 50;
      }

      headers.forEach((header, colIndex) => {
        doc.rect(50 + colIndex * colWidth, yPosition, colWidth, rowHeight)
           .stroke();
        doc.fontSize(8)
           .font('Helvetica')
           .text(String(row[header.key] || ''), 55 + colIndex * colWidth, yPosition + 5, {
             width: colWidth - 10,
             align: 'left'
           });
      });

      yPosition += rowHeight;
    });

    doc.end();
    stream.on('finish', () => resolve(filename));
    stream.on('error', reject);
  });
};

