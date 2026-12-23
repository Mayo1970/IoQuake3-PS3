// Sofdec movies of the Dreamcast disc.
typedef struct sfd_s sfd_t;

sfd_t *SFD_Open( fileHandle_t file, int *texWidth, int *texHeight );
void SFD_Close( sfd_t *sfd );
qboolean SFD_Run( sfd_t *sfd, int msec, qboolean silent, byte *out, qboolean *dirty );
