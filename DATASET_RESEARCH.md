# KSCOS Dataset Research

**Research date:** 2026-11-30  
**Decision:** No dataset was downloaded or used to populate production menu records. License/provenance must be cleared before commercial use.

| Dataset | Source / size | Fields and intended use | License / commercial use | KSCOS assessment |
|---|---|---|---|---|
| Khana Indian Cuisine Dataset | Creator page: [Khana](https://khana.omkarprabhu.in/); reported 131K+ images, 80 Indian dish classes, about 6.4 GB | Food image classes could support an offline visual-classification research baseline; it contains no trustworthy shop stock, price, or availability | Creator states images are not owned and use is for non-commercial research/education; commercial redistribution/training is not cleared | Do not use in commercial KSCOS without rights from image owners. Not a menu source. |
| Food-101 | [ETH CVL dataset page](https://vision.ee.ethz.ch/datasets.html); 101 classes, 101,000 images, about 5 GB | General food-image classification baseline; classes do not model campus inventory or service state | The dataset page/paper does not provide a clear commercial license. Treat rights as unresolved; do not assume commercial use | Research only after legal review; weak fit for Indian campus recommendations. |
| Zomato Delivery Operations Analytics | [Kaggle source](https://www.kaggle.com/datasets/saurabhbadole/zomato-delivery-operations-analytics-dataset); third-party mirror reports 45,584 original rows × 20 and a cleaned 38,964 × 22 version | Reported courier age/rating, coordinates, timestamps, weather, traffic, vehicle, order type, festival, city, duration and derived distance/speed; potential exploratory delivery-time analysis | Kaggle original license was not verified. A mirror's metadata/license does not automatically grant rights to the original data. Commercial use unresolved | Do not ingest or train before original provenance/license review; coordinates and worker/customer attributes require privacy review. Campus transferability is low. |
| Food Delivery Dataset from India for Delivery Time Prediction | [Zenodo record 18370027](https://zenodo.org/records/18370027); 1.2 MB Excel, published 2026-01-25 | Delivery-time prediction context; workbook fields were not inspected/downloaded in this audit | Record declares CC BY 4.0; attribution required. Validate record and content before use | Small candidate for exploratory benchmark only; not representative proof of KSCOS accuracy and not production data. |

## Safe future data pipeline

1. Maintain a dataset registry with exact source/version, acquisition date, license text, attribution, permitted use, file hashes and provenance.
2. Keep research artifacts separate from production catalog and user data.
3. Do not use student identity, addresses, order histories, or precise delivery coordinates for public training. Use consent, minimization, aggregation and retention limits.
4. Establish label quality and train/validation/test split by time and operational unit to limit leakage.
5. Benchmark a transparent rule-based ETA/recommendation baseline against the candidate model; report calibration and error by campus conditions before deployment.
6. Recheck licenses and provenance before commercial use, redistribution or model release.

Dataset size/license details are source-reported and should be rechecked when selecting a real pipeline. No data download, training, or production integration was performed.
