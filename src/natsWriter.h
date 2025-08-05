/*
 * Copyright The async-profiler authors
 * SPDX-License-Identifier: Apache-2.0
 */

#ifndef _NATSWRITER_H
#define _NATSWRITER_H

#include "writer.h"

#ifdef NATS_SUPPORT
#include <nats/nats.h>
#endif

class NatsWriter : public Writer {
  private:
#ifdef NATS_SUPPORT
    natsConnection* _nc;
    char* _subject;
    bool _connected;
    char* _buffer;
    size_t _buffer_size;
    size_t _buffer_used;
    static const size_t BUFFER_SIZE = 1024 * 1024; // 1MB buffer
#else
    void* _nc;
    char* _subject;
    bool _connected;
    char* _buffer;
    size_t _buffer_size;
    size_t _buffer_used;
#endif

    void flush();
    void publishBuffer();

  public:
    NatsWriter(const char* nats_url, const char* subject);
    ~NatsWriter();

    bool is_connected() const;
    virtual void write(const char* data, size_t len);
};

#endif // _NATSWRITER_H