// Fake <sys/param.h> for off-platform (Linux) test builds. Provides MNAMELEN for the
// detach path. The real Linux header does not define it.
#ifndef FAKE_SYS_PARAM_H
#define FAKE_SYS_PARAM_H

#define MNAMELEN 1024

#endif // FAKE_SYS_PARAM_H
