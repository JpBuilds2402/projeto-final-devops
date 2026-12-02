# Monitoramento, Observabilidade e Teste de Carga — QuickPizza

Projeto prático de DevOps focado na conteinerização, observabilidade em tempo real, alertas automatizados de disponibilidade e análise de desempenho sob carga da aplicação **QuickPizza** (ADS — Universidade Vila Velha).

**Autores:**

* João Pedro Evangelista Ribeiro
* Pedro Henrique Sousa França

---

## Arquitetura da Solução

| Serviço         | Imagem / Build                    | Porta  | Função na Arquitetura           |
|:--------------- |:--------------------------------- |:------:|:------------------------------- |
| **quickpizza**  | Build local (`Dockerfile`)        | `3333` | Aplicação alvo monitorada       |
| **cadvisor**    | `gcr.io/cadvisor/cadvisor:latest` | `8080` | Coleta métricas dos contentores |
| **prometheus**  | `prom/prometheus:latest`          | `9090` | Armazena séries temporais       |
| **grafana**     | `grafana/grafana:latest`          | `3000` | Dashboards em tempo real        |
| **uptime-kuma** | `louislam/uptime-kuma:1`          | `3001` | Monitoramento HTTP e alertas    |

---

## Pré-requisitos e Execução

1. **Clonar o repositório e configurar o ambiente:**

   ```bash
   git clone https://github.com/JpBuilds2402/projeto-final-devops.git
   cd projeto-final-devops
   cp .env.example .env
   ```

   Preencha `DISCORD_WEBHOOK_URL` no ficheiro `.env` com o webhook de notificações.

2. **Subir e verificar os contentores:**

   ```bash
   docker compose up -d
   docker compose ps
   ```

3. **Interfaces locais:** QuickPizza (`:3333`), Grafana (`:3000`), Uptime Kuma (`:3001`), Prometheus (`:9090`) e cAdvisor (`:8080`).

---

## Cenários de Teste e Evidências

### Estado Normal em Repouso

* ![Dashboard Grafana em Repouso](docs/evidencias/Grafana_Dashboard_UP.jpeg)
* ![Monitor Uptime Kuma Ativo](docs/evidencias/Kuma_UP.jpeg)

### Cenário 1 — Indisponibilidade (`docker stop quickpizza`)

* ![Uptime Kuma Detetando Queda](docs/evidencias/Kuma_Down.jpeg)
* ![Alerta de Indisponibilidade no Discord](docs/evidencias/Kuma_Down_notification.jpeg)

### Cenário 2 — Recuperação (`docker start quickpizza`)

* ![Notificação de Recuperação](docs/evidencias/Kuma_UP_notification.jpeg)

### Cenário 3 — Teste de Carga (Apache JMeter: 150 threads, 10s ramp-up, 10 loops)

Plano guardado em `docs/teste-carga-quickpizza.jmx` (1.500 pedidos HTTP GET):

* ![Configuração do Plano no JMeter](docs/evidencias/JMeter_Config.jpeg)
* ![Summary Report JMeter](docs/evidencias/JMeter_Summary.jpeg)
* ![Picos no Grafana sob Carga](docs/evidencias/Grafana_Carga.jpeg)

---

## Análise Técnica dos Resultados

| Indicador                     | Repouso    | Sob Carga (1.500 pedidos)    |
|:----------------------------- |:----------:|:----------------------------:|
| **Consumo de CPU**            | `~0,5%`    | `~4,1%` (pico)               |
| **Consumo de Memória RAM**    | `~7,0 MiB` | `~11,5 MiB` (pico)           |
| **Tráfego de Rede (RX / TX)** | `< 64 B/s` | `~11 KiB/s` / `~12 KiB/s`    |
| **Latência Média / Máxima**   | `~9 ms`    | `1 ms` média / `7 ms` máxima |
| **Vazão (*Throughput*)**      | —          | `149,9 pedidos/s`            |
| **Taxa de Erro**              | `0,00%`    | `0,00%`                      |

A aplicação **QuickPizza** processou **149,9 pedidos/s** com latência média de **1 ms** e **0,00% de erros**, mantendo a CPU abaixo de **4,5%** e a RAM abaixo de **12 MiB**.

## Segurança

* O ficheiro `.env` está protegido no `.gitignore`; apenas `.env.example` é versionado.
