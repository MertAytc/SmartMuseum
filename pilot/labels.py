from pathlib import Path
import json
import qrcode
from reportlab.pdfgen import canvas
from reportlab.lib.utils import ImageReader
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont

folder = Path(__file__).resolve().parent
assets = folder.parent / 'assets'
works = {w['id']: w for w in json.loads((assets / 'works.json').read_text('utf8'))}
devices = json.loads((assets / 'beacons.json').read_text('utf8'))['devices']
pdfmetrics.registerFont(TTFont('Label', 'Vera.ttf'))
pdf = canvas.Canvas(str(folder / 'QR.pdf'), pagesize=(595, 842))
pdf.setTitle('SmartMuseum | Pilot')
for device in devices:
    w = works[device['artworkId']]
    pdf.setFillColorRGB(.05, .17, .21)
    pdf.setFont('Helvetica-Bold', 14)
    pdf.drawString(36, 795, 'SmartMuseum')
    pdf.drawImage(str(folder.parent / w['imageAsset']), 36, 228, 523, 540,
                  preserveAspectRatio=True, anchor='c')
    code = qrcode.make(w['qrPayload']).get_image().convert('RGB')
    pdf.drawImage(ImageReader(code), 405, 34, 160, 160)
    for title, size, y in [(w['tr']['title'], 21, 146),
                           (w['en']['title'], 18, 114),
                           (w['artist'], 14, 75)]:
        pdf.setFont('Label', min(size, 355 / pdfmetrics.stringWidth(title, 'Label', 1)))
        pdf.drawString(36, y, title)
    pdf.showPage()
pdf.save()
