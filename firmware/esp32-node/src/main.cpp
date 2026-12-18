#include <WiFi.h>
#include <PubSubClient.h>
#include "secrets.h"

// Independent PoC firmware transcription based on the code supplied by the owner.
// Sensor scaling factors are preserved from the supplied snippet and have NOT
// been independently validated or calibrated. Review before relying on values.

const char* ssid = WIFI_SSID;
const char* password = WIFI_PASSWORD;
const char* mqtt_server = MQTT_SERVER;
const int mqtt_port = MQTT_PORT;
const char* mqtt_username = MQTT_USERNAME;
const char* mqtt_password = MQTT_PASSWORD;
const char* mqtt_topic = "alerta/esp32-02";

const char* device_id = "esp32-02";
const char* central = "LAB-01";

WiFiClient espClient;
PubSubClient client(espClient);

// Digital inputs
const int PIN_PTA = 2;
const int PIN_CFE = 4;
const int PIN_RECT = 16;
const int PIN_BAT = 19;
const int PIN_FUS = 18;
const int PIN_GE = 5;

// Analog inputs
const int PIN_TEMP_ANALOG = 34;
const int PIN_VOLT_ANALOG = 35;
const int PIN_CORR_ANALOG = 32;

unsigned long lastUpdate = 0;
const unsigned long intervalo = 5000;

void setup_wifi() {
  delay(100);
  Serial.println("\nConnecting to Wi-Fi...");
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("\nWi-Fi connected");
}

void reconnect() {
  while (!client.connected()) {
    Serial.print("Connecting to MQTT...");
    if (client.connect("ESP32Client-LAB-01", mqtt_username, mqtt_password)) {
      Serial.println("Connected to MQTT broker");
    } else {
      Serial.print("MQTT connection failed, state: ");
      Serial.println(client.state());
      delay(2000);
    }
  }
}

void setup() {
  Serial.begin(115200);

  pinMode(PIN_PTA, INPUT);
  pinMode(PIN_CFE, INPUT);
  pinMode(PIN_RECT, INPUT);
  pinMode(PIN_BAT, INPUT);
  pinMode(PIN_FUS, INPUT);
  pinMode(PIN_GE, INPUT);

  setup_wifi();
  client.setServer(mqtt_server, mqtt_port);
}

void loop() {
  if (WiFi.status() != WL_CONNECTED) {
    setup_wifi();
  }

  if (!client.connected()) {
    reconnect();
  }
  client.loop();

  const unsigned long currentTime = millis();
  if (currentTime - lastUpdate >= intervalo) {
    lastUpdate = currentTime;

    const int puerta = digitalRead(PIN_PTA);
    const int cfe = digitalRead(PIN_CFE);
    const int rectificador = digitalRead(PIN_RECT);
    const int baterias = digitalRead(PIN_BAT);
    const int fusible = digitalRead(PIN_FUS);
    const int ge = digitalRead(PIN_GE);

    const float temp_adc = analogRead(PIN_TEMP_ANALOG);
    const float volt_adc = analogRead(PIN_VOLT_ANALOG);
    const float corr_adc = analogRead(PIN_CORR_ANALOG);

    // Original conversion factors supplied by the owner; verify against the
    // actual ESP32 ADC characteristics, sensor datasheets, and conditioning circuit.
    const float temp = (temp_adc * 5 / 4095.0) * 100.0;
    const float volt_real = (volt_adc * 62.0) / 4095.0;
    const float corr_real = (corr_adc * 200.0) / 4095.0;

    String payload = "{";
    payload += "\"device_id\":\"" + String(device_id) + "\",";
    payload += "\"central\":\"" + String(central) + "\",";
    payload += "\"puerta\":" + String(puerta) + ",";
    payload += "\"rectificador\":" + String(rectificador) + ",";
    payload += "\"fusible\":" + String(fusible) + ",";
    payload += "\"ge\":" + String(ge) + ",";
    payload += "\"temp\":" + String(temp, 2) + ",";
    payload += "\"voltaje\":" + String(volt_real, 2) + ",";
    payload += "\"corriente\":" + String(corr_real, 2) + ",";
    payload += "\"cfe\":" + String(cfe) + ",";
    payload += "\"baterias\":" + String(baterias);
    payload += "}";

    Serial.println("Publishing MQTT telemetry:");
    Serial.println(payload);

    if (!client.publish(mqtt_topic, payload.c_str())) {
      Serial.println("MQTT publish failed");
    }
  }
}
