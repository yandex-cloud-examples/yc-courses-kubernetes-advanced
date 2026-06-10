{{/*
Expand the name of the chart.
*/}}
{{- define "servicemonitor.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "servicemonitor.fullname" -}}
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
{{- define "servicemonitor.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "servicemonitor.labels" -}}
helm.sh/chart: {{ include "servicemonitor.chart" . }}
{{ include "servicemonitor.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "servicemonitor.selectorLabels" -}}
app.kubernetes.io/name: {{ include "servicemonitor.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Get namespace for ServiceMonitor
*/}}
{{- define "servicemonitor.namespace" -}}
{{- if .namespace }}
{{- .namespace }}
{{- else }}
{{- $.Release.Namespace }}
{{- end }}
{{- end }}

{{/*
Get name for ServiceMonitor
*/}}
{{- define "servicemonitor.instanceName" -}}
{{- if .name }}
{{- .name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- include "servicemonitor.fullname" $ }}
{{- end }}
{{- end }}
