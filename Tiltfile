# Tiltfile for local Kubernetes development

# Build the Docker image with live update support
# Uses Dockerfile.dev which includes nodemon for auto-reload
docker_build(
  'k8s-test-app',
  '.',
  dockerfile='Dockerfile.dev',
  live_update=[
    # Fall back to full rebuild if Dockerfile changes
    fall_back_on(['./Dockerfile.dev', './package.json']),

    # Sync local files to container for faster updates
    # Nodemon will automatically detect changes and restart the server
    sync('./server.js', '/app/server.js'),
    sync('./nodemon.json', '/app/nodemon.json'),
  ],
)

# Apply Kubernetes manifests
k8s_yaml(['k8s/deployment-local.yaml', 'k8s/service.yaml'])

# Configure the k8s-test-app resource
k8s_resource(
  'k8s-test-app',
  port_forwards='8080:8080',
  labels=['app'],
  # Auto init disabled to prevent auto-reload issues
  auto_init=True,
  # Trigger mode for rebuilds
  trigger_mode=TRIGGER_MODE_AUTO,
)

# Watch for changes to trigger rebuilds
watch_file('server.js')
watch_file('package.json')
watch_file('Dockerfile')

# Print helpful startup message
print("""
╔══════════════════════════════════════════════════════════════╗
║  🚀 Tilt is running your K8s Test App!                      ║
╠══════════════════════════════════════════════════════════════╣
║  📱 Web UI:   http://localhost:8080                          ║
║  🎛️  Tilt UI:  http://localhost:10350                        ║
║                                                              ║
║  💡 Edit server.js and watch it auto-reload!                ║
║  📊 Check the Tilt UI for logs and resource status          ║
╚══════════════════════════════════════════════════════════════╝
""")
