# Ficha da base: INMET, estações automáticas de São Paulo capital

*Criada em 14/12/2026. Script: `scripts/11_inmet_sp.R`. Base gerada: `bases/inmet_sp_diario_estacao.rds`. Brutos: `raw/inmet/` (CSV por estação e ano).*

## Órgão, fonte e data
- **Órgão:** Instituto Nacional de Meteorologia (INMET).
- **Fonte:** "Dados Históricos Anuais", https://portal.inmet.gov.br/dadoshistoricos. Um zip por ano (`/uploads/dadoshistoricos/AAAA.zip`) com um CSV por estação automática do Brasil.
- **Baixado em:** 14/12/2026. Zip de 2025 com Last-Modified 20/03/2026. O de 2026 vai até 30/11/2026.

## Estações usadas
| Código | Nome | Lat / Lon | Altitude | Observação |
|---|---|---|---|---|
| A701 | São Paulo - Mirante (Mirante de Santana, zona norte) | -23,496 / -46,620 | 785,6 m | fundação 25/07/2006; série no projeto de jul/2006 a nov/2026 (zips 2006–2026, baixados em 14/12/2026) |
| A771 | São Paulo - Interlagos (zona sul) | dados no cabeçalho do CSV | | série começa em 14/03/2018; 87 dias sem rajada em 2024, 28 em 2021 |

## Campos usados (cabeçalho do CSV)
- `Data` / `DATA (YYYY-MM-DD)`: formato muda (barra a partir de 2019, hífen em 2018).
- `Hora UTC` / `HORA (UTC)`: hora em UTC (formato `0000 UTC` ou `00:00`). Convertida para o dia local (America/Sao_Paulo).
- `PRECIPITAÇÃO TOTAL, HORÁRIO (mm)`: somada no dia; dia com menos de 20 horas válidas vira NA.
- `VENTO, RAJADA MAXIMA (m/s)`: máximo do dia. Convertido para km/h (× 3,6) na análise.
- `VENTO, VELOCIDADE HORARIA (m/s)`: máximo diário do vento médio horário (`vel_max`), usado para a escala Beaufort. Em 20 anos a A701 nunca passou da força 6 nessa medida: a média horária não capta rajadas de tempestades convectivas.
- Valor ausente: `-9999`. Decimal com vírgula; arquivo em Latin-1; 8 linhas de cabeçalho com metadados da estação.

## Documentado x inferido
- **Documentado (no próprio arquivo):** código, nome, coordenadas, altitude, data de fundação, nomes e unidades das colunas, hora em UTC, -9999 como ausente.
- **Inferido / não documentado:** o INMET não publica junto aos zips um manual de qualidade dos dados das estações automáticas. Não está claro se há controle de qualidade ou revisão posterior dos valores. Procurado no portal de dados históricos e na página de download; sem nota técnica anexa. A "rajada máxima" é a maior rajada registrada na hora, em ponto único; não representa o vento em toda a cidade.

## Critérios de extremo usados (14/12/2026)
- Chuva: índices ETCCDI/OMM, percentis 95 (44,0 mm) e 99 (72,7 mm) dos dias com chuva ≥ 1 mm, base A701 2006–2025.
- Rajada: percentis locais 98 (59 km/h) e 99,5 (71 km/h) da rajada máxima diária, base A701 2006–2025, na lógica de Klawa e Ulbrich (2003). Não há norma da OMM para rajada extrema.

## Cobertura e limitações para o uso no projeto
- Duas estações para ~1.500 km². Tempestades localizadas podem não aparecer (ex.: em 03/11/2023 as estações registraram rajada máxima de 66 km/h).
- Agregado da cidade usado na análise: máximo das duas estações no dia (rajada e chuva).
- Revisões: o zip do ano corrente é atualizado ao longo do ano; anos fechados parecem estáveis (não verificado).

## Base legal / licença
- Dados públicos do governo federal, divulgados pelo INMET em portal aberto. Licença específica não localizada na página de download.
