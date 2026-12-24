#define NUM_GENS	(3)
#define NUM_SIZES	(10)
#define NUM_COLORS	(4)

typedef struct _DataRecord {
    unsigned short count[NUM_GENS][NUM_SIZES][NUM_COLORS];
} DataRecord;
