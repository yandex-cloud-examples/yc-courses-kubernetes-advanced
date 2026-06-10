{{/*
Expand the name of the chart.
*/}}
{{- define "gwin-resources.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "gwin-resources.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "gwin-resources.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "gwin-resources.labels" -}}
helm.sh/chart: {{ include "gwin-resources.chart" . }}
{{ include "gwin-resources.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "gwin-resources.selectorLabels" -}}
app.kubernetes.io/name: {{ include "gwin-resources.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Check if annotations map is not empty
*/}}
{{- define "gwin-resources.hasAnnotations" -}}
{{- if and . (kindIs "map" .) (gt (len .) 0) }}
{{- true -}}
{{- end }}
{{- end }}

{{/*
Gateway annotations documentation:
Reference: https://yandex.cloud/ru/docs/managed-kubernetes/gwin-ref/gateway
*/}}

