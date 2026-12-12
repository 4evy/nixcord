#![cfg(target_os = "macos")]
#![deny(unsafe_op_in_unsafe_fn, clippy::undocumented_unsafe_blocks)]

use objc2_core_foundation::{
    CFData, CFDictionary, CFError, CFMutableDictionary, CFRetained, CFString,
    CFType,
};

type Attributes = CFDictionary<CFString, CFType>;
type MutableAttributes = CFMutableDictionary<CFString, CFType>;
type ItemResult = *mut *const CFType;
type KeyError = *mut *mut CFError;

// SAFETY: Security exports these immutable string constants for the lifetime
// of the process. Use the actual C symbols for dyld's replacement pairs
#[link(name = "Security", kind = "framework")]
unsafe extern "C" {
    safe static kSecAttrAccessGroup: &'static CFString;
    safe static kSecAttrAccessible: &'static CFString;
    safe static kSecAttrApplicationTag: &'static CFString;
    safe static kSecAttrService: &'static CFString;
    safe static kSecPrivateKeyAttrs: &'static CFString;
    safe static kSecUseAuthenticationUI: &'static CFString;
    safe static kSecUseDataProtectionKeychain: &'static CFString;

    fn SecItemCopyMatching(
        query: Option<&Attributes>,
        result: ItemResult,
    ) -> i32;
    fn SecItemAdd(query: Option<&Attributes>, result: ItemResult) -> i32;
    fn SecItemDelete(query: Option<&Attributes>) -> i32;
    fn SecKeyCreateRandomKey(
        parameters: Option<&Attributes>,
        error: KeyError,
    ) -> *mut CFType;
}

fn mutable_copy(
    attributes: &Attributes,
) -> Option<CFRetained<MutableAttributes>> {
    // SAFETY: Use the default allocator and variable capacity. The copy
    // preserves the types and retaining callbacks of libdave's dictionary
    unsafe {
        let copy = CFMutableDictionary::new_copy(
            None,
            0,
            Some(attributes.as_opaque()),
        )?;
        Some(CFRetained::cast_unchecked(copy))
    }
}

fn string_matches(
    attributes: &Attributes,
    key: &CFString,
    expected: &'static str,
) -> bool {
    attributes
        .get(key)
        .and_then(|value| value.downcast::<CFString>().ok())
        .is_some_and(|value| value == CFString::from_static_str(expected))
}

fn namespaced_tag(attributes: &Attributes) -> Option<CFRetained<CFData>> {
    let tag = attributes
        .get(kSecAttrApplicationTag)?
        .downcast::<CFData>()
        .ok()?
        .to_vec();
    tag.starts_with(b"discord-secure-frames-key-")
        .then(|| CFData::from_bytes(&[b"nixcord-", tag.as_slice()].concat()))
}

fn login_keychain_copy(
    attributes: &Attributes,
) -> Option<CFRetained<MutableAttributes>> {
    let copy = mutable_copy(attributes)?;
    copy.remove(kSecAttrAccessGroup);
    copy.remove(kSecUseDataProtectionKeychain);
    copy.remove(kSecAttrAccessible);
    // Allow macOS to prompt if a new ad-hoc signature is not yet trusted
    copy.remove(kSecUseAuthenticationUI);
    Some(copy)
}

fn dave_query(query: &Attributes) -> Option<CFRetained<MutableAttributes>> {
    let (key, value): (_, CFRetained<CFType>) = if string_matches(
        query,
        kSecAttrService,
        "Discord Secure Frames Key",
    ) {
        (
            kSecAttrService,
            CFString::from_static_str("Nixcord DAVE Signing Key").into(),
        )
    } else {
        (kSecAttrApplicationTag, namespaced_tag(query)?.into())
    };
    let copy = login_keychain_copy(query)?;
    copy.set(key, &value);
    Some(copy)
}

fn dave_parameters(
    parameters: &Attributes,
) -> Option<CFRetained<MutableAttributes>> {
    let private = parameters
        .get(kSecPrivateKeyAttrs)?
        .downcast::<CFDictionary>()
        .ok()?;
    // SAFETY: libdave builds the private attributes with the same CFString
    // keys and CFType values as the top-level Security dictionary
    let private: &Attributes = unsafe { private.cast_unchecked() };
    let tag = namespaced_tag(private)?;
    let private_copy = mutable_copy(private)?;
    private_copy.set(kSecAttrApplicationTag, &tag);
    let copy = login_keychain_copy(parameters)?;
    copy.set(kSecPrivateKeyAttrs, &private_copy);
    Some(copy)
}

// Keep the rewritten dictionary alive until Security returns. All other
// calls, including null queries, must receive the original pointer
fn with_dave_attributes<R>(
    original: Option<&Attributes>,
    rewrite: fn(&Attributes) -> Option<CFRetained<MutableAttributes>>,
    call: impl FnOnce(Option<&Attributes>) -> R,
) -> R {
    let dave = original.filter(|attributes| {
        string_matches(
            attributes,
            kSecAttrAccessGroup,
            "53Q6R32WPB.com.hnc.dave-persistent-keys",
        )
    });
    match dave.and_then(rewrite) {
        Some(copy) => call(Some(&copy)),
        None => call(original),
    }
}

unsafe extern "C" fn copy_matching(
    query: Option<&Attributes>,
    result: ItemResult,
) -> i32 {
    with_dave_attributes(query, dave_query, |query| {
        // SAFETY: Forward the caller's output slot unchanged
        unsafe { SecItemCopyMatching(query, result) }
    })
}

unsafe extern "C" fn add_item(
    query: Option<&Attributes>,
    result: ItemResult,
) -> i32 {
    with_dave_attributes(query, dave_query, |query| {
        // SAFETY: Forward the caller's output slot unchanged
        unsafe { SecItemAdd(query, result) }
    })
}

unsafe extern "C" fn delete_item(query: Option<&Attributes>) -> i32 {
    with_dave_attributes(query, dave_query, |query| {
        // SAFETY: The original query or its copy stays live through the call
        unsafe { SecItemDelete(query) }
    })
}

unsafe extern "C" fn create_key(
    parameters: Option<&Attributes>,
    error: KeyError,
) -> *mut CFType {
    with_dave_attributes(parameters, dave_parameters, |parameters| {
        // SAFETY: Forward the caller's error slot and return ownership intact
        unsafe { SecKeyCreateRandomKey(parameters, error) }
    })
}

#[repr(C)]
struct Interpose<F>(F, F);

type ItemFn = unsafe extern "C" fn(Option<&Attributes>, ItemResult) -> i32;

#[repr(C)]
struct Hooks {
    copy_matching: Interpose<ItemFn>,
    add_item: Interpose<ItemFn>,
    delete_item: Interpose<unsafe extern "C" fn(Option<&Attributes>) -> i32>,
    create_key: Interpose<
        unsafe extern "C" fn(Option<&Attributes>, KeyError) -> *mut CFType,
    >,
}

// Leave SecItemUpdate alone since libdave's best-effort update sets a
// protection attribute that does not apply to the login Keychain
// SAFETY: dyld reads consecutive pairs of replacement and original function
// pointers. Both repr(C) structs contain only these pointer-sized fields
#[used]
#[unsafe(link_section = "__DATA,__interpose")]
static HOOKS: Hooks = Hooks {
    copy_matching: Interpose(copy_matching, SecItemCopyMatching),
    add_item: Interpose(add_item, SecItemAdd),
    delete_item: Interpose(delete_item, SecItemDelete),
    create_key: Interpose(create_key, SecKeyCreateRandomKey),
};
