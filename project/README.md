# بستهٔ پیش‌تولید لوگوموشن «هاتف شهر»

این بسته شامل manifest منابع، برنامهٔ پیش‌تولید، cue sheet قفل‌شده از نظر فریم، اسکریپت‌های رندر و QA و گزارش واقعی موانع است. مستر ویدیو در این بسته وجود ندارد.

## ساختار

- `01_sources/source_manifest.json`: metadata واقعی منابع Drive و ورودی‌های گم‌شده
- `02_analysis/preproduction_plan.md`: مشخصات هدف، متن قفل‌شده، استوری‌بورد و پالت
- `02_analysis/cue_sheet.json`: زمان‌بندی 480 فریم و وضعیت pending برای cueهای صوتی
- `03_work/render_master.sh`: اسکریپت encode برای محیط دارای FFmpeg
- `03_work/qa_master.sh`: اسکریپت ffprobe، decode، loudness و استخراج stills
- `04_frames/`: محل موردنیاز فریم‌های 0 تا 479؛ خالی است چون رندر انجام نشد
- `05_audio/`: محل موردنیاز صوت تأییدشده؛ خالی است
- `06_master/DELIVERY_REPORT.md`: گزارش واقعی وضعیت تحویل

## پیش‌نیاز رندر

FFmpeg با libx265 و AAC، ffprobe، فایل‌های فریم native 3840×2160 و صوت تأییدشده لازم است. هیچ یک از این ورودی‌های رندر در بسته قرار ندارد.
