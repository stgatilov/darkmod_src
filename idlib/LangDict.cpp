/*****************************************************************************
The Dark Mod GPL Source Code

This file is part of the The Dark Mod Source Code, originally based
on the Doom 3 GPL Source Code as published in 2011.

The Dark Mod Source Code is free software: you can redistribute it
and/or modify it under the terms of the GNU General Public License as
published by the Free Software Foundation, either version 3 of the License,
or (at your option) any later version. For details, see LICENSE.TXT.

Project: The Dark Mod (http://www.thedarkmod.com/)

******************************************************************************/

#include "precompiled.h"
#pragma hdrstop


bool idLangDict::isStrPlaceholder( const char *key ) {
	return idStr::Cmpn( key, STRTABLE_STR, STRTABLE_STR_LENGTH ) == 0;
}

/*
============
idLangDict::Clear
============
*/
void idLangDict::Clear( void ) {
	mapStr.Clear();
}

/*
============
idLangDict::LoadLegacy
============
*/
bool idLangDict::LoadLegacy( const char *fileName, const idStr &remap ) {
	Clear();

	const char *buffer = NULL;
	idLexer src( LEXFL_NOFATALERRORS | LEXFL_NOSTRINGCONCAT | LEXFL_ALLOWMULTICHARLITERALS | LEXFL_ALLOWBACKSLASHSTRINGCONCAT );

	int len = idLib::fileSystem->ReadFile( fileName, (void**)&buffer );
	if ( len <= 0 ) {
		// let whoever called us deal with the failure (so sys_lang can be reset)
		return false;
	}
    src.LoadMemory(buffer, static_cast<int>(strlen(buffer)), fileName);
	if ( !src.IsLoaded() ) {
		return false;
	}

	idToken tok, tok2;
	src.ExpectTokenString( "{" );
	while ( src.ReadToken( &tok ) ) {
		if ( tok == "}" ) {
			break;
		}
		if ( src.ReadToken( &tok2 ) ) {
			if ( tok2 == "}" ) {
				break;
			}
			idStr key = tok;
			idStr value = tok2;
			{
				// Tels: fix #2812, some characters like 0xFF ("я" in russian) are not rendered
				// in the GUI, so replace them (as the font contains the characters elsewhere).
				// If we were given a replacement table, use it to exchange the characters:
				value.RemapI18nLegacy( remap.Length() / 2, remap.c_str() );
			}
			assert( isStrPlaceholder(key) );
			mapStr.Set( key, value );
		}
	}
	idLib::common->Printf( "I18N: %i strings read from %s\n", mapStr.Num(), fileName );
	idLib::fileSystem->FreeFile( (void*)buffer );
	
	return true;
}

/*
============
idLangDict::Merge
============
*/
void idLangDict::Merge( const idLangDict &dict, bool override ) {
	for (int i = 0; i < dict.mapStr.CellsNum(); i++) {
		const idKeyVal<idStr, idStr> &kv = dict.mapStr.Ptr()[i];
		if (dict.mapStr.IsEmpty(kv))
			continue;

		if (override) {
			mapStr.Set(kv.key, kv.value);
		} else {
			mapStr.AddIfNew(kv.key, kv.value);
 		}
	}
}

/*
============
idLangDict::GetString
============
*/
const char *idLangDict::GetString( const char *str ) const {
	if ( str == NULL || str[0] == '\0' ) {
		return "";
	}

	if ( isStrPlaceholder( str ) ) {
		// #str_xyz placeholder
		if ( idKeyVal<idStr, idStr> *elem = mapStr.Find( str ) )
			return elem->value;
		idLib::common->Warning( "Unknown string id %s", str );
		return str;
	}

	// full-text replacement
	if ( idKeyVal<idStr, idStr> *elem = mapStr.Find( str ) ) {
		str = elem->value;
	}

	// remove tie-breaker IDs from string regardless of translations
	int begId = idStr::FindText(str, STRTABLE_ID_START);
	if (begId >= 0) {
		int endId = idStr::FindText(str, STRTABLE_ID_END, true, begId + STRTABLE_ID_LEN);
		if (endId >= 0) {
			// thread-unsafe!
			static idStr result;
			result.Clear();
			result.Append(str + 0, begId);
			result.Append(str + endId + STRTABLE_ID_LEN);
			return result.c_str();
		}
	}

	return str;
}

/*
============
idLangDict::Contains
============
*/
bool idLangDict::Contains( const char *str ) const {
	return mapStr.Find( str ) != NULL;
}

/*
============
idLangDict::AddKeyVal
============
*/
void idLangDict::AddKeyVal( const char *key, const char *val ) {
	bool added = mapStr.Set( key, val );
	assert( added );
}
