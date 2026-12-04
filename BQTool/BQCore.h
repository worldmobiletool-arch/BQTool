/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */
#ifndef BQCore_h
#define BQCore_h

#import <Foundation/Foundation.h>
#import <dispatch/dispatch.h>

NS_ASSUME_NONNULL_BEGIN

/* ---------- localization / log ---------- */
NSString *BQLocalizedString(NSString *key);
NSString *BQDocuments(void);
NSString *BQLogPath(void);
void BQLog(NSString *format, ...);

/* ---------- app group ---------- */
NSString * _Nullable BQGroupID(void);
NSString * _Nullable BQGroupRoot(void);

/* ---------- queue / init ---------- */
dispatch_queue_t BQWorkQueue(void);
BOOL BQCoreInit(void);

/* ---------- sandbox escape (MCM) ---------- */
/* Returns a sandbox-extension token (>= 0) on success, negative on failure.
 * On success *outEscaped receives the escaped (accessible) path. */
long long BQEscape(NSString *path, NSString * _Nullable * _Nullable outEscaped);
void BQEndEscape(long long token);

/* ---------- container helpers ---------- */
NSArray<NSString *> *BQContainerRoots(void);
NSArray<NSDictionary *> *BQListContainers(NSString *root);
NSDictionary *BQContainerInfo(NSString *container);

/* ---------- container file IO (all escape internally) ---------- */
NSData * _Nullable BQReadPath(NSString *container, NSString *rel, NSString * _Nullable * _Nullable err);
NSArray<NSString *> * _Nullable BQListPath(NSString *container, NSString *rel, NSString * _Nullable * _Nullable err);
BOOL BQWritePath(NSString *container, NSString *rel, NSData *data, NSString * _Nullable * _Nullable err);
BOOL BQDeletePath(NSString *container, NSString *rel, NSString * _Nullable * _Nullable err);
NSDictionary * _Nullable BQStatPath(NSString *container, NSString *rel, NSString * _Nullable * _Nullable err);

/* ---------- probe access ---------- */
BOOL BQCheckAccess(NSString *path, BOOL probe, NSString * _Nullable * _Nullable err);

NS_ASSUME_NONNULL_END
#endif
/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */