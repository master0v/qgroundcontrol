# QGCNext: Alexei's build of QGroundControl. Configure with -DQGC_CUSTOM_DIR=qgcnext
# Its own name and bundle id, so it sits next to the official app in the menu bar and Dock, with its own settings file.
set(QGC_APP_NAME "QGCNext" CACHE STRING "Application name" FORCE)
set(QGC_PACKAGE_NAME "us.masterov.qgcnext" CACHE STRING "Package identifier" FORCE)
set(QGC_MACOS_BUNDLE_ID "us.masterov.qgcnext" CACHE STRING "macOS bundle identifier" FORCE)
