# Gebelik Risk Takip Sistemi (Türkçe özet)

Hamile kullanıcının evde ölçtüğü altı değerden (yaş, büyük ve küçük tansiyon, kan şekeri, vücut ısısı, nabız) gebelik riskini **düşük / orta / yüksek** olarak tahmin eden, her sonucu **SHAP** ile açıklayan ve ölçüm geçmişini takip eden uçtan uca bir sistem.

> Bu proje eğitim amaçlıdır. Tıbbi cihaz değildir, tanı koymaz.

## Bileşenler

| Katman | Teknoloji | Görevi |
| --- | --- | --- |
| Mobil uygulama | Flutter, Riverpod, go_router, dio, fl_chart | Giriş/kayıt, ölçüm formu, sonuç ve açıklama, geçmiş, grafikler, PDF rapor, CSV/Excel içe aktarma, Türkçe/İngilizce arayüz |
| API | FastAPI, Pydantic, JWT, bcrypt | REST uç noktaları, doğrulama, birim dönüşümü (mg/dL → mmol/L, °C → °F), klinik uyarılar |
| Veritabanı | PostgreSQL, SQLAlchemy 2, Alembic | users, measurements, predictions, model_versions tabloları |
| Model | TensorFlow/Keras ANN + scikit-learn, XGBoost, SHAP | Risk tahmini ve açıklaması |
| Altyapı | Docker Compose, GitHub Actions | Tek komutla kurulum, her push'ta otomatik test |

## Geçen yılki projeden farkı

Geçen yılki meme kanseri projesindeki yapı (Keras ANN + FastAPI + Flutter) korundu. Üzerine şunlar eklendi:

- Kullanıcı hesabı ve JWT ile güvenli giriş
- PostgreSQL veritabanı, şema göçleri (Alembic) ve her kullanıcıya ait ölçüm geçmişi
- Dört modelin (ANN, Lojistik Regresyon, Random Forest, XGBoost) 5 katlı çapraz doğrulama ile karşılaştırılması
- Her tahmin için SHAP açıklaması ("riskinizi en çok tansiyon artırdı")
- Modelden bağımsız klinik uyarı kuralları (tansiyon ≥ 140/90, ateş, nabız, kan şekeri, üst üste yüksek risk)
- Tansiyon ve risk grafikleri, PDF rapor, CSV/Excel içe aktarma
- Otomatik testler (backend kapsamı %96), CI, Docker

## Veri setindeki önemli bulgu

UCI Maternal Health Risk veri setindeki 1014 satırın **562'si birebir tekrar**. Tekrarlar silinmeden yapılan değerlendirmede aynı kayıt hem eğitimde hem testte yer aldığı için başarı yapay olarak yükselir:

| Random Forest, 5 katlı CV | Satır | Doğruluk | Macro F1 |
| --- | --- | --- | --- |
| Tekrarlarla | 1012 | 0.85 | 0.86 |
| Tekrarlar silinmiş | 451 | 0.64 | 0.57 |

Bu projede tekrarlar en başta silinir ve sonuçlar hiç görülmemiş kayıtlar üzerinde raporlanır. Yüksek riskli gebeliği kaçırmamak en önemli hedef olduğu için ana metrik **yüksek risk duyarlılığı (recall)** seçildi.

## Sonuçlar (test seti, 91 benzersiz kayıt)

| Model | Doğruluk | Macro F1 | Yüksek risk recall |
| --- | --- | --- | --- |
| **ANN (kullanılan)** | 0.66 | 0.62 | 0.78 |
| Lojistik Regresyon | 0.60 | 0.58 | 0.61 |
| Random Forest | 0.71 | 0.62 | 0.87 |
| XGBoost | 0.66 | 0.56 | 0.70 |

Ayrıntılar: [model kartı](model-card.md). UML diyagramları (use case, sınıf, ER, sequence, activity, bileşen): [architecture.md](architecture.md).

## Çalıştırma

```bash
cp .env.example .env
docker compose up --build                                   # API: http://localhost:8000/docs
docker compose exec api python -m app.scripts.seed_demo     # demo@example.com / demo1234

cd mobile && flutter pub get && flutter run
```
