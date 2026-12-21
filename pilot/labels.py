from pathlib import Path
import json
import qrcode
from reportlab.pdfgen import canvas
from reportlab.lib.utils import ImageReader

folder = Path(__file__).resolve().parent
labels = canvas.Canvas(str(folder/'QR.pdf'),pagesize=(595,842))
for i,w in enumerate(json.loads((folder.parent/'assets/works.json').read_text('utf8'))):
    payload = w['qrPayload']
    img = qrcode.make(payload).get_image().convert('RGB')
    y = 610-i*260
    labels.drawImage(ImageReader(img),40,y,190,190)
    labels.setFillColorRGB(.06,.17,.21)
    labels.setFont('Helvetica-Bold',21)
    labels.drawString(245,y+118,w['originalTitle'])
    labels.setFont('Helvetica',15)
    labels.drawString(245,y+88,w['artist'])
    labels.setFont('Helvetica-Bold',11)
    labels.drawString(245,y+45,'SMARTMUSEUM     /     '+payload)
    if i<2:
        labels.setDash(4,4)
        labels.line(32,y-34,563,y-34)
labels.save()
