# GitHub Publishing Guide

This guide explains how to publish the independent IoT telemetry monitoring PoC as a clear engineering portfolio repository. The public repository must contain only material that the maintainer owns or is authorized to share.

## 1. Publication principles

- Preserve the supplied application behavior. Do not change firmware logic, sensor scaling, MQTT topics, Docker Compose service behavior, or Terraform resources merely to make the repository look more polished.
- Sanitize only identifying or secret values using consistent placeholders. Keep a private copy of the original source files outside the public repository.
- Distinguish the original ISP project context from this independently reproducible public PoC. Do not claim that the public GCP deployment has been tested until it has actually been deployed and validated.
- Label evidence accurately: owner-reported, included as a reference, tested locally, tested on GCP, or not yet verified.
- Never publish employer-owned diagrams, source code, customer data, production telemetry, credentials, internal addresses, phone numbers, or operational details without explicit authorization.

## 2. Prepare the local working copy

1. Keep the original ZIP as an untouched backup.
2. Extract the sanitized starter repository into a working folder named `iot-telemetry-monitoring-poc`.
3. Keep original employer/project files and the private handoff notes outside this folder. The files `HANDOFF_FOR_NEXT_LLM.md` and `NEXT_LLM_PROMPT.md` are private working documents and must not be committed to the public repository.
4. Review the project tree before staging anything. The intended public structure is:

```text
iot-telemetry-monitoring-poc/
├── README.md
├── .gitignore
├── .env.example
├── docs/
│   ├── 01-project-overview.md
│   ├── 02-goals-and-requirements.md
│   ├── 03-bill-of-materials.md
│   ├── 04-system-architecture.md
│   ├── 05-data-model-and-mqtt.md
│   ├── 06-deployment-guide.md
│   ├── 07-observability-and-dashboards.md
│   ├── 08-security-considerations.md
│   ├── 09-testing-and-limitations.md
│   └── 10-github-publishing-guide.md
├── firmware/
│   └── esp32-node/
├── deploy/
│   ├── docker-compose/
│   ├── mosquitto/
│   ├── telegraf/
│   └── terraform-gcp/
└── assets/
    ├── architecture/
    └── screenshots/
```

5. Do not add local `.env`, `secrets.h`, Mosquitto `password_file`, Terraform state, `terraform.tfvars`, private keys, certificates, or runtime data. The `.gitignore` files are intended to exclude these, but verify the result yourself.

## 3. Create the GitHub repository

1. Sign in to GitHub and select **New repository**.
2. Use the name `iot-telemetry-monitoring-poc`.
3. Use a concise description such as:

   `Independent IoT telemetry monitoring PoC using ESP32, MQTT, Telegraf, InfluxDB, Grafana, Docker Compose, and Google Cloud Terraform.`

4. Choose **Public** only after completing the privacy/IP review in Section 7. Until then, create it as **Private** or keep the working copy local.
5. Because this folder already contains a README, `.gitignore`, and project files, do not ask GitHub to initialize another README, license, or `.gitignore`.
6. Do not add a license until you have confirmed that you own the code and have the right to license every included component. Without a license, GitHub users do not automatically receive permission to reuse the code.

## 4. Add architecture diagrams and screenshots

### 4.1 IoT telemetry architecture

The Mermaid diagram in `docs/04-system-architecture.md` is the primary diagram of this PoC. GitHub renders Mermaid code blocks inside Markdown files. Keep the Mermaid source in the repository so reviewers can inspect and edit it. A PNG/SVG export is optional, not required.

The telemetry path must be presented separately from any ISP access-network context diagram:

`ESP32 → MQTT broker → Telegraf → InfluxDB → Grafana`

If you export the Mermaid diagram, use a descriptive filename such as `assets/architecture/iot-telemetry-data-flow.png`.

### 4.2 ISP FTTH context diagram

The supplied FTTH diagram can only be used if you confirm that it is generic and that you have permission to publish it. If approved, copy it to:

`assets/architecture/ftth-access-network-context.webp`

Describe it as a **high-level ISP access-network context diagram**. Do not describe it as the IoT data-flow architecture, and do not imply it is the exact topology of the ISP deployment unless that disclosure is explicitly authorized.

To embed an image in a Markdown file, use a relative path. From the root `README.md`:

```markdown
![High-level ISP FTTH network context](assets/architecture/ftth-access-network-context.webp)

_Figure: Illustrative access-network context; not the IoT telemetry pipeline._
```

From a file inside `docs/`, prefix the path with `../assets/`, for example:

```markdown
![IoT telemetry architecture](../assets/architecture/iot-telemetry-data-flow.png)
```

### 4.3 Grafana screenshot

The supplied Grafana screenshot is **not safe to publish in its current form**. It visibly contains a central/site name, an RPU identifier, customer-related information, capacity values, and operational status. Do not copy the original image into the public repository.

If you are authorized to share a screenshot, create a separate redacted export and save it as:

`assets/screenshots/grafana-dashboard-redacted.webp`

Remove or irreversibly redact all site/central names, equipment/RPU identifiers, customer counts, operational data not approved for release, internal addresses, account identifiers, and any other identifying details. Review the exported image at full resolution. Do not use a screenshot from the original ISP environment as proof that this public PoC has been reproduced; caption it as reference evidence from the prior project context, if its release is authorized.

Embed the approved version in Markdown like this:

```markdown
![Redacted Grafana dashboard reference](../assets/screenshots/grafana-dashboard-redacted.webp)

_Figure: Redacted dashboard reference. This image is not evidence of a GCP deployment of this public PoC._
```

### 4.4 Phone notification screenshots

Do not add phone screenshots until names, phone numbers, chat/account identifiers, message metadata, timestamps that reveal operational schedules, and company/customer names have been reviewed and removed where necessary. The screenshots show only what is visibly displayed; do not use them to claim TTS generation, outbound voice calls, Polly integration, or call routing unless separate technical evidence establishes those functions.

## 5. Check the repository before the first commit

Run the following from the repository root. These commands inspect the working tree; they do not deploy infrastructure or change application behavior.

```bash
# Inspect the complete file list
find . -type f -not -path './.git/*' | sort

# Confirm local secrets and Terraform state are ignored
git check-ignore -v .env firmware/esp32-node/include/secrets.h deploy/mosquitto/password_file deploy/terraform-gcp/terraform.tfvars deploy/terraform-gcp/terraform.tfstate

# Review potentially sensitive strings; manually inspect every result
grep -RniIE 'password|secret|token|api[_-]?key|private key|BEGIN .*PRIVATE KEY|[0-9]{1,3}(\.[0-9]{1,3}){3}' \
  --exclude-dir=.git --exclude='*.md' .

# Check whitespace and accidental conflict markers
git diff --check
```

The search will find legitimate variable names, placeholders, documentation examples, and reserved documentation IPs. Do not blindly delete every match; inspect each one and verify that no real credential or identifying value remains. Also inspect image contents manually: text searches cannot find details embedded in screenshots.

Review these files in particular:

- `.env.example`: values must be obvious placeholders, never live credentials.
- `firmware/esp32-node/include/secrets.example.h`: only placeholders.
- `deploy/mosquitto/acl.example`: neutral test identity and topic only.
- `deploy/terraform-gcp/terraform.tfvars.example`: no real project ID or public IP.
- `docs/04-system-architecture.md` and `docs/05-data-model-and-mqtt.md`: use sanitized identifiers consistent with the example firmware.
- `.gitignore` and `deploy/terraform-gcp/.gitignore`: local secrets, Terraform state, plans, and runtime data are ignored.

Do not run `terraform apply` as part of publishing the GitHub repository. Infrastructure deployment is a separate activity requiring review of project, network, access rules, and costs.

## 6. Initialize Git and publish the first commit

Set your Git author information. Use an email address you are comfortable displaying publicly, or GitHub's provided `noreply` address.

```bash
git config --global user.name "Your Display Name"
git config --global user.email "YOUR_GITHUB_NOREPLY_EMAIL"
```

Initialize the repository and stage only the public project directories and files:

```bash
git init -b main
git add README.md .gitignore .env.example docs firmware deploy assets
git status --short
git diff --cached --check
```

Inspect the staged file list carefully. Confirm that private handoff files, local credentials, Terraform state, screenshots awaiting approval, and original employer files are absent. Then create the first commit:

```bash
git commit -m "docs: publish IoT telemetry monitoring PoC"
```

Connect the new GitHub repository and push the branch:

```bash
git remote add origin https://github.com/YOUR_GITHUB_USERNAME/iot-telemetry-monitoring-poc.git
git push -u origin main
```

The first commit is a normal initial publication. Do not invent earlier commits or collaboration history.

## 7. Public-release privacy and intellectual-property gate

Before switching the GitHub repository to Public, confirm all of the following:

- No employer-owned source code, configuration, runbooks, topology, IP plan, customer records, phone numbers, or production telemetry is included.
- The two private handoff documents are not in the public repository.
- The uploaded ISP FTTH diagram is either omitted or confirmed as publishable by its rights holder.
- The Grafana and phone screenshots are omitted until redacted and approved for publication.
- No real Wi-Fi, MQTT, InfluxDB, Grafana, cloud, Twilio, Meta, or other API credentials are present. Rotate any credential that was previously exposed and may still be active.
- The entire Git history has been reviewed. If a secret was ever committed, deleting it in a later commit is not enough; remove it from history and rotate it. This starter repository has no prior Git history, so do not manufacture one.
- The README distinguishes owner-reported prior behavior from independently tested behavior in this public PoC.
- A license is added only after ownership and redistribution rights are confirmed.

## 8. Make the repository useful to internship reviewers

After publishing, complete the GitHub **About** description and add relevant topics such as:

- `iot`
- `esp32`
- `mqtt`
- `telegraf`
- `influxdb`
- `grafana`
- `docker-compose`
- `terraform`
- `google-cloud`
- `observability`

Pin this repository on your GitHub profile after the README is complete. Keep the README focused on the engineering problem, architecture, reproducibility, current status, and limitations. Avoid inflated terms such as production-ready, enterprise-grade, highly available, AI-powered, or end-to-end tested unless the corresponding behavior has actually been implemented and verified.

A reviewer should be able to answer these questions quickly:

1. What problem does the PoC address?
2. What are the components and how does telemetry move through them?
3. What hardware and software are needed?
4. How can a synthetic message be tested without access to the original ISP environment?
5. What has actually been tested, and what remains unverified?
6. What security limitations are documented?

## 9. Suggested first-release checklist

- [ ] Repository name, description, and README are accurate.
- [ ] Public folder structure matches the documentation.
- [ ] Private handoff documents are excluded.
- [ ] No live credentials, private addresses, project identifiers, or customer/site identifiers remain.
- [ ] Images are either omitted or approved, sanitized, and correctly captioned.
- [ ] Mermaid architecture renders on GitHub.
- [ ] `.gitignore` excludes local secrets and Terraform state.
- [ ] README states that the GCP deployment is not verified until it has actually been tested.
- [ ] The public release does not claim production deployment or features that are not demonstrated in this repository.
- [ ] License decision is made only after code ownership and publication rights are confirmed.

## 10. Official GitHub references

- [Creating a new repository](https://docs.github.com/en/repositories/creating-and-managing-repositories/creating-a-new-repository)
- [About Git and publishing an existing local project](https://docs.github.com/en/get-started/using-git/about-git)
- [Creating Mermaid diagrams on GitHub](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams)
- [Markdown images and relative paths](https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax)
