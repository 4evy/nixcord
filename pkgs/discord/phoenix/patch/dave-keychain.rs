use std::ffi::{c_char, c_void};
use std::ptr::null;
use std::slice;

type CfRef = *const c_void;
type OsStatus = i32;
const UTF8: u32 = 0x0800_0100;

#[link(name = "CoreFoundation", kind = "framework")]
unsafe extern "C" {
    fn CFGetTypeID(value: CfRef) -> usize;
    fn CFRelease(value: CfRef);
    fn CFStringGetTypeID() -> usize;
    fn CFStringGetLength(string: CfRef) -> isize;
    fn CFStringGetCString(
        string: CfRef,
        buffer: *mut c_char,
        capacity: isize,
        encoding: u32,
    ) -> u8;
    fn CFStringCreateWithCString(
        allocator: CfRef,
        string: *const c_char,
        encoding: u32,
    ) -> CfRef;
    fn CFDataGetTypeID() -> usize;
    fn CFDataGetLength(data: CfRef) -> isize;
    fn CFDataGetBytePtr(data: CfRef) -> *const u8;
    fn CFDataCreateMutable(allocator: CfRef, capacity: isize) -> CfRef;
    fn CFDataAppendBytes(data: CfRef, bytes: *const u8, length: isize);
    fn CFDictionaryGetTypeID() -> usize;
    fn CFDictionaryGetValue(dictionary: CfRef, key: CfRef) -> CfRef;
    fn CFDictionaryCreateMutableCopy(
        allocator: CfRef,
        capacity: isize,
        dictionary: CfRef,
    ) -> CfRef;
    fn CFDictionaryRemoveValue(dictionary: CfRef, key: CfRef);
    fn CFDictionarySetValue(dictionary: CfRef, key: CfRef, value: CfRef);
}

#[allow(non_upper_case_globals)]
#[link(name = "Security", kind = "framework")]
unsafe extern "C" {
    static kSecAttrAccessGroup: CfRef;
    static kSecAttrAccessible: CfRef;
    static kSecAttrApplicationTag: CfRef;
    static kSecAttrService: CfRef;
    static kSecPrivateKeyAttrs: CfRef;
    static kSecUseAuthenticationUI: CfRef;
    static kSecUseDataProtectionKeychain: CfRef;

    fn SecItemCopyMatching(query: CfRef, result: *mut CfRef) -> OsStatus;
    fn SecItemAdd(attributes: CfRef, result: *mut CfRef) -> OsStatus;
    fn SecItemDelete(query: CfRef) -> OsStatus;
    fn SecKeyCreateRandomKey(parameters: CfRef, error: *mut CfRef) -> CfRef;
}

struct OwnedCf(CfRef);

impl Drop for OwnedCf {
    fn drop(&mut self) {
        // SAFETY: Each OwnedCf holds the +1 from a successful CF Create or Copy
        unsafe { CFRelease(self.0) }
    }
}

impl OwnedCf {
    unsafe fn copy_dictionary(dictionary: CfRef) -> Self {
        // SAFETY: The caller supplies a live dictionary; NULL selects the
        // default allocator and zero preserves the original capacity policy
        let copy =
            unsafe { CFDictionaryCreateMutableCopy(null(), 0, dictionary) };
        assert!(!copy.is_null(), "could not copy Keychain attributes");
        Self(copy)
    }
}

unsafe fn string_matches<const N: usize>(
    value: CfRef,
    expected: &[u8; N],
) -> bool {
    // SAFETY: Callers pass a live CF dictionary value or NULL. Check the type
    // before using string APIs and provide a buffer of exactly N bytes
    unsafe {
        if value.is_null()
            || CFGetTypeID(value) != CFStringGetTypeID()
            || CFStringGetLength(value) != (N - 1) as isize
        {
            return false;
        }
        let mut bytes = [0; N];
        CFStringGetCString(value, bytes.as_mut_ptr().cast(), N as isize, UTF8)
            != 0
            && bytes == *expected
    }
}

unsafe fn is_dave_group(attributes: CfRef) -> bool {
    // SAFETY: Security supplies a live dictionary for each non-null argument
    unsafe {
        !attributes.is_null()
            && string_matches(
                CFDictionaryGetValue(attributes, kSecAttrAccessGroup),
                b"53Q6R32WPB.com.hnc.dave-persistent-keys\0",
            )
    }
}

unsafe fn dave_tag(dictionary: &CfRef) -> Option<&[u8]> {
    // SAFETY: The caller keeps this dictionary and its immutable CFData live
    // throughout the borrow. A nonempty CFData has contiguous byte storage
    unsafe {
        let tag = CFDictionaryGetValue(*dictionary, kSecAttrApplicationTag);
        if tag.is_null() || CFGetTypeID(tag) != CFDataGetTypeID() {
            return None;
        }
        let length = CFDataGetLength(tag) as usize;
        let prefix = b"discord-secure-frames-key-";
        if length < prefix.len() {
            return None;
        }
        let bytes = slice::from_raw_parts(CFDataGetBytePtr(tag), length);
        bytes.starts_with(prefix).then_some(bytes)
    }
}

unsafe fn namespace_tag(destination: CfRef, tag: &[u8]) {
    // SAFETY: The destination is mutable and retains inserted values. Append
    // reads only the supplied byte slices, both valid for the duration
    unsafe {
        let namespace = b"nixcord-";
        let data =
            CFDataCreateMutable(null(), (namespace.len() + tag.len()) as isize);
        assert!(!data.is_null(), "could not allocate DAVE key tag");
        let data = OwnedCf(data);
        CFDataAppendBytes(data.0, namespace.as_ptr(), namespace.len() as isize);
        CFDataAppendBytes(data.0, tag.as_ptr(), tag.len() as isize);
        CFDictionarySetValue(destination, kSecAttrApplicationTag, data.0);
    }
}

unsafe fn copy_for_login_keychain(attributes: CfRef) -> OwnedCf {
    // SAFETY: The caller supplies a live dictionary; only the copy is mutated
    unsafe {
        let copy = OwnedCf::copy_dictionary(attributes);
        CFDictionaryRemoveValue(copy.0, kSecAttrAccessGroup);
        CFDictionaryRemoveValue(copy.0, kSecUseDataProtectionKeychain);
        CFDictionaryRemoveValue(copy.0, kSecAttrAccessible);
        // Allow macOS to prompt if a new ad-hoc signature is not yet trusted
        CFDictionaryRemoveValue(copy.0, kSecUseAuthenticationUI);
        copy
    }
}

unsafe fn copy_dave_query(query: CfRef) -> Option<OwnedCf> {
    // SAFETY: Security supplies a live dictionary for each non-null argument;
    // only its mutable copy is changed, and it retains inserted values
    unsafe {
        if !is_dave_group(query) {
            return None;
        }
        let service = CFDictionaryGetValue(query, kSecAttrService);
        if string_matches(service, b"Discord Secure Frames Key\0") {
            let copy = copy_for_login_keychain(query);
            let name = CFStringCreateWithCString(
                null(),
                c"Nixcord DAVE Signing Key".as_ptr(),
                UTF8,
            );
            assert!(!name.is_null(), "could not allocate DAVE service name");
            let name = OwnedCf(name);
            CFDictionarySetValue(copy.0, kSecAttrService, name.0);
            Some(copy)
        } else {
            let tag = dave_tag(&query)?;
            let copy = copy_for_login_keychain(query);
            namespace_tag(copy.0, tag);
            Some(copy)
        }
    }
}

unsafe extern "C" fn copy_matching(
    query: CfRef,
    result: *mut CfRef,
) -> OsStatus {
    // SAFETY: The original call's output pointer is forwarded unchanged
    unsafe {
        let copy = copy_dave_query(query);
        SecItemCopyMatching(copy.as_ref().map_or(query, |copy| copy.0), result)
    }
}

unsafe extern "C" fn add_item(query: CfRef, result: *mut CfRef) -> OsStatus {
    // SAFETY: The original call's output pointer is forwarded unchanged
    unsafe {
        let copy = copy_dave_query(query);
        SecItemAdd(copy.as_ref().map_or(query, |copy| copy.0), result)
    }
}

unsafe extern "C" fn delete_item(query: CfRef) -> OsStatus {
    // SAFETY: The query or its copy stays live through the original API call
    unsafe {
        let copy = copy_dave_query(query);
        SecItemDelete(copy.as_ref().map_or(query, |copy| copy.0))
    }
}

unsafe extern "C" fn create_key(parameters: CfRef, error: *mut CfRef) -> CfRef {
    // SAFETY: Security supplies a live dictionary for non-null parameters. The
    // nested value is checked before copying and error is passed through intact
    unsafe {
        if !is_dave_group(parameters) {
            return SecKeyCreateRandomKey(parameters, error);
        }
        let private = CFDictionaryGetValue(parameters, kSecPrivateKeyAttrs);
        if private.is_null() || CFGetTypeID(private) != CFDictionaryGetTypeID()
        {
            return SecKeyCreateRandomKey(parameters, error);
        }
        let Some(tag) = dave_tag(&private) else {
            return SecKeyCreateRandomKey(parameters, error);
        };
        let private_copy = OwnedCf::copy_dictionary(private);
        namespace_tag(private_copy.0, tag);
        let copy = copy_for_login_keychain(parameters);
        CFDictionarySetValue(copy.0, kSecPrivateKeyAttrs, private_copy.0);
        SecKeyCreateRandomKey(copy.0, error)
    }
}

#[repr(C)]
struct Interpose(*const (), *const ());

// SAFETY: These pairs hold immutable addresses of functions, not shared data
unsafe impl Sync for Interpose {}

// Leave SecItemUpdate alone: libdave's best-effort update sets a protection
// attribute that does not apply to the login Keychain
#[used]
#[unsafe(link_section = "__DATA,__interpose")]
static HOOKS: [Interpose; 4] = [
    Interpose(copy_matching as *const (), SecItemCopyMatching as *const ()),
    Interpose(add_item as *const (), SecItemAdd as *const ()),
    Interpose(delete_item as *const (), SecItemDelete as *const ()),
    Interpose(create_key as *const (), SecKeyCreateRandomKey as *const ()),
];
