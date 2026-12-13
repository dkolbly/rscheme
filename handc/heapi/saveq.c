/*-----------------------------------------------------------------*-C-*---
 * File:    %p%
 *
 *          Copyright (C)1997 Donovan Kolbly <d.kolbly@rscheme.org>
 *          as part of the RScheme project, licensed for free use.
 *          See <http://www.rscheme.org/> for the latest information.
 *
 * File version:     %I%
 * File mod date:    %E% %U%
 * System build:     %b%
 *
 *------------------------------------------------------------------------*/

#include <stdlib.h>
#include <rscheme/smemory.h>
#include "saveq.h"

void hi_init_queue_n( SaveQueue *q, UINT_WORD init_cap )
{
  q->count = 0;
  q->cap = init_cap;
  q->contents = (struct queue_entry *)
    malloc( init_cap * sizeof(struct queue_entry) );
  q->ptr = 0;
}

void hi_init_queue( SaveQueue *q )
{
  hi_init_queue_n( q, 32 );
}

void hi_enqueue_item2( SaveQueue *q, obj item, obj orig_class )
{
  if (q->count >= q->cap)
    {
      q->cap *= 2;
      q->contents = (struct queue_entry *)
	realloc( q->contents, q->cap * sizeof(struct queue_entry) );
    }
  q->contents[q->count].thing = item;
  q->contents[q->count].orig_class = orig_class;
  q->count++;
}

void hi_enqueue_item( SaveQueue *q, obj item )
{
  hi_enqueue_item2( q, item, CLASSOF_PTR(item) );
}

struct queue_entry *hi_dequeue_item( SaveQueue *q )
{
  if (q->ptr < q->count)
    return &q->contents[q->ptr++];
  else
    return NULL;
}


void hi_free_queue( SaveQueue *q )
{
  free( q->contents );
}
