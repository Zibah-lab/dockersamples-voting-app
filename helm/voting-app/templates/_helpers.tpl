{{/*
Resolve a service image reference.
- Uses global.imageRegistry as prefix if set (with service name for custom registries, or direct repo if no registry override).
- Per-service image.tag takes precedence over global.imageTag so targeted rollback drills (--set vote.image.tag=broken-tag-999) work cleanly.
*/}}
{{- define "voting-app.image" -}}
{{- $svcName := .name -}}
{{- $svc := .service -}}
{{- $global := .global -}}
{{- $tag := $svc.image.tag | default $global.imageTag | default "latest" -}}
{{- if $global.imageRegistry -}}
{{- printf "%s/%s:%s" ($global.imageRegistry | trimSuffix "/") $svcName $tag -}}
{{- else -}}
{{- printf "%s:%s" $svc.image.repository $tag -}}
{{- end -}}
{{- end -}}

{{/*
Common labels
*/}}
{{- define "voting-app.labels" -}}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/part-of: voting-app
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" }}
{{- end -}}

{{/*
Resolve the Secret name used for PostgreSQL credentials
*/}}
{{- define "voting-app.postgresSecretName" -}}
{{- .Values.postgres.auth.existingSecret | default .Values.postgres.auth.secretName -}}
{{- end -}}
