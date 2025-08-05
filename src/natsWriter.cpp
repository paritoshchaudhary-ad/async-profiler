/*
 * Copyright The async-profiler authors
 * SPDX-License-Identifier: Apache-2.0
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "natsWriter.h"
#include "log.h"

#ifdef NATS_SUPPORT

NatsWriter::NatsWriter(const char* nats_url, const char* subject) 
    : _nc(NULL), _subject(NULL), _connected(false), _buffer(NULL), _buffer_size(BUFFER_SIZE), _buffer_used(0) {
    
    if (nats_url == NULL || subject == NULL) {
        _err = NATS_INVALID_ARG;
        return;
    }

    // Initialize NATS library
    natsStatus s = nats_Open(-1);
    if (s != NATS_OK) {
        Log::error("Failed to initialize NATS library: %s", natsStatus_GetText(s));
        _err = 1;
        return;
    }

    // Create connection options
    natsOptions* opts = NULL;
    s = natsOptions_Create(&opts);
    if (s != NATS_OK) {
        Log::error("Failed to create NATS options: %s", natsStatus_GetText(s));
        _err = 1;
        return;
    }

    // Set connection URL
    s = natsOptions_SetURL(opts, nats_url);
    if (s != NATS_OK) {
        Log::error("Failed to set NATS URL: %s", natsStatus_GetText(s));
        natsOptions_Destroy(opts);
        _err = 1;
        return;
    }

    // Connect to NATS
    s = natsConnection_Connect(&_nc, opts);
    if (s != NATS_OK) {
        Log::error("Failed to connect to NATS server at %s: %s", nats_url, natsStatus_GetText(s));
        natsOptions_Destroy(opts);
        _err = 1;
        return;
    }

    natsOptions_Destroy(opts);

    // Copy subject
    _subject = (char*)malloc(strlen(subject) + 1);
    if (_subject == NULL) {
        Log::error("Failed to allocate memory for NATS subject");
        natsConnection_Close(_nc);
        _nc = NULL;
        _err = 1;
        return;
    }
    strcpy(_subject, subject);

    // Allocate buffer
    _buffer = (char*)malloc(_buffer_size);
    if (_buffer == NULL) {
        Log::error("Failed to allocate buffer for NATS writer");
        free(_subject);
        _subject = NULL;
        natsConnection_Close(_nc);
        _nc = NULL;
        _err = 1;
        return;
    }

    _connected = true;
    Log::info("Connected to NATS server at %s, publishing to subject: %s", nats_url, subject);
}

NatsWriter::~NatsWriter() {
    if (_connected && _buffer_used > 0) {
        flush();
    }

    if (_buffer != NULL) {
        free(_buffer);
    }

    if (_subject != NULL) {
        free(_subject);
    }

    if (_nc != NULL) {
        natsConnection_Close(_nc);
        natsConnection_Destroy(_nc);
    }

    nats_Close();
}

bool NatsWriter::is_connected() const {
    return _connected;
}

void NatsWriter::write(const char* data, size_t len) {
    if (!_connected || _nc == NULL || data == NULL || len == 0) {
        return;
    }

    // If this write would exceed buffer, flush first
    if (_buffer_used + len > _buffer_size) {
        flush();
    }

    // If data is larger than buffer, send directly
    if (len > _buffer_size) {
        natsStatus s = natsConnection_Publish(_nc, _subject, data, len);
        if (s != NATS_OK) {
            Log::error("Failed to publish large data to NATS: %s", natsStatus_GetText(s));
            _err = 1;
        }
        return;
    }

    // Add to buffer
    memcpy(_buffer + _buffer_used, data, len);
    _buffer_used += len;
}

void NatsWriter::flush() {
    if (_buffer_used > 0) {
        publishBuffer();
    }
}

void NatsWriter::publishBuffer() {
    if (!_connected || _nc == NULL || _buffer_used == 0) {
        return;
    }

    natsStatus s = natsConnection_Publish(_nc, _subject, _buffer, _buffer_used);
    if (s != NATS_OK) {
        Log::error("Failed to publish buffered data to NATS: %s", natsStatus_GetText(s));
        _err = 1;
    } else {
        Log::debug("Published %zu bytes to NATS subject: %s", _buffer_used, _subject);
    }

    _buffer_used = 0;
}

#else

// Stub implementation when NATS support is not compiled
NatsWriter::NatsWriter(const char* nats_url, const char* subject) 
    : _nc(NULL), _subject(NULL), _connected(false), _buffer(NULL), _buffer_size(0), _buffer_used(0) {
    (void)nats_url;
    (void)subject;
    Log::warn("NATS support not compiled into this build");
    _err = 1;
}

NatsWriter::~NatsWriter() {
    // Nothing to clean up in fallback mode
}

bool NatsWriter::is_connected() const {
    return false;
}

void NatsWriter::write(const char* data, size_t len) {
    (void)data;
    (void)len;
    // No-op when NATS support is disabled
}

void NatsWriter::flush() {
    // No-op when NATS support is disabled
}

void NatsWriter::publishBuffer() {
    // No-op when NATS support is disabled
}

#endif // NATS_SUPPORT