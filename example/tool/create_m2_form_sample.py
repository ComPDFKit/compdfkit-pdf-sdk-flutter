# Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
#
# THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
# AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
# UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
# This notice may not be removed from this file.

"""Regenerate the single-page Forms Demo fixture using reportlab."""
from pathlib import Path
from reportlab.pdfgen import canvas
from reportlab.lib.colors import HexColor, white
from pypdf import PdfReader

output = Path(__file__).resolve().parents[1] / 'assets/m2_form_sample.pdf'
pdf = canvas.Canvas(str(output), pagesize=(595, 760), invariant=True)
pdf.setTitle('Customer profile - Forms Demo')
pdf.setAuthor('ComPDFKit')
blue, dark, muted = map(HexColor, ['#2563EB', '#263249', '#667085'])
pdf.setFillColor(blue)
pdf.roundRect(44, 650, 507, 64, 8, fill=1, stroke=0)
pdf.setFillColor(white)
pdf.setFont('Helvetica-Bold', 20)
pdf.drawString(64, 682, 'Customer profile')
pdf.setFont('Helvetica', 10)
pdf.drawString(64, 664, 'Select a field in the demo panel, edit its value, then apply.')
form = pdf.acroForm
for label, y in [('Customer name', 600), ('Newsletter', 500), ('Country', 418), ('Office', 318)]:
    pdf.setFillColor(dark)
    pdf.setFont('Helvetica-Bold', 12)
    pdf.drawString(56, y, label)
common = dict(borderColor=HexColor('#D0D5DD'), fillColor=HexColor('#F8FAFC'), textColor=dark, forceBorder=True)
form.textfield(name='Customer name', tooltip='Customer name', value='Alex', x=56, y=550, width=480, height=34, fontSize=12, **common)
form.checkbox(name='Newsletter', tooltip='Newsletter', x=56, y=466, size=20, checked=False, buttonStyle='check', **common)
pdf.setFillColor(muted)
pdf.setFont('Helvetica', 11)
pdf.drawString(88, 472, 'Receive product updates')
form.choice(name='Country', tooltip='Country', x=56, y=368, width=480, height=34, options=['Canada', 'Japan', 'Taiwan'], value='Canada', fieldFlags='combo', fontSize=12, **common)
form.listbox(name='Office', tooltip='Office', x=56, y=210, width=480, height=88, options=['Taipei', 'Tokyo', 'Toronto'], value='Taipei', fontSize=12, **common)
pdf.setFillColor(muted)
pdf.setFont('Helvetica', 10)
pdf.drawString(56, 154, 'Changes apply to the current document. Download PDF to keep a copy.')
pdf.showPage()
pdf.save()
reader = PdfReader(output)
fields = reader.get_fields()
assert set(fields) == {'Customer name', 'Newsletter', 'Country', 'Office'}
widgets = [a.get_object() for a in reader.pages[0]['/Annots']]
assert {a['/T'] for a in widgets} == set(fields)
assert all(a.get('/AP', {}).get('/N') for a in widgets)
assert fields['Customer name']['/V'] == 'Alex'
assert all(str(a.get('/V')) == str(fields[a['/T']].get('/V')) for a in widgets)
print(f'Created {output}; {len(fields)} interactive fields verified.')
