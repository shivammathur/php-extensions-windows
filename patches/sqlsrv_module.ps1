param([string]$file)

# PHP 8.7 uses designated initializers, which cannot be mixed with SQLSRV's positional C++ fields.
$header = 'sizeof(zend_module_entry), ZEND_MODULE_API_NO, ZEND_DEBUG, USING_ZTS'
$globals = @'
sizeof(zend_${1}_globals),
#ifdef ZTS
    &${1}_globals_id,
#else
    &${1}_globals,
#endif
    0, 0
'@
$init = Get-Content $file -Raw
$init = $init -replace 'STANDARD_MODULE_HEADER_EX', $header
$init = $init -replace 'STANDARD_MODULE_HEADER', "$header, NULL, NULL"
$init = $init -replace 'PHP_MODULE_GLOBALS\((\w+)\)', $globals
$init = $init -replace 'STANDARD_MODULE_PROPERTIES_EX', 'NULL, false, static_cast<zend_module_type>(0), NULL, 0, ZEND_MODULE_BUILD_ID'
$init | Set-Content $file -Encoding UTF8 -NoNewline
